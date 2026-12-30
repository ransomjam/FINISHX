import { config } from '../../config';
import { logger } from '../../common/logger';

interface GeminiGenerateOptions {
  systemInstruction: string;
  prompt: string;
  temperature?: number;
  maxOutputTokens?: number;
  responseMimeType?: 'text/plain' | 'application/json';
}

interface GeminiResponsePayload {
  candidates?: Array<{
    content?: {
      parts?: Array<{ text?: string }>;
    };
    finishReason?: string;
  }>;
  error?: {
    code?: number;
    message?: string;
    status?: string;
  };
}

class GeminiService {
  private readonly fallbackModel = 'gemini-2.0-flash';

  isConfigured(): boolean {
    return Boolean(config.GEMINI_API_KEY && config.GEMINI_API_KEY.trim().length > 10);
  }

  async generateText(options: GeminiGenerateOptions): Promise<string | null> {
    if (!this.isConfigured()) {
      return null;
    }

    const primaryModel = config.GEMINI_MODEL || 'gemini-2.5-flash';
    const result = await this.callModel(primaryModel, options);
    if (result !== undefined) {
      return result;
    }

    // Automatic fallback if primary model is temporarily unavailable or 404
    if (primaryModel !== this.fallbackModel) {
      const fallbackResult = await this.callModel(this.fallbackModel, options);
      if (fallbackResult !== undefined) {
        return fallbackResult;
      }
    }

    return null;
  }

  async generateJson<T>(options: Omit<GeminiGenerateOptions, 'responseMimeType'>): Promise<T | null> {
    const raw = await this.generateText({
      ...options,
      responseMimeType: 'application/json',
    });
    if (!raw) return null;

    try {
      const cleaned = raw
        .trim()
        .replace(/^```(?:json)?\s*/i, '')
        .replace(/\s*```$/i, '')
        .trim();
      return JSON.parse(cleaned) as T;
    } catch (error) {
      logger.warn('Gemini returned non-JSON payload, attempting recovery:', {
        snippet: raw.slice(0, 180),
        error: error instanceof Error ? error.message : String(error),
      });
      // Attempt to salvage JSON object inside surrounding text
      const start = raw.indexOf('{');
      const end = raw.lastIndexOf('}');
      if (start !== -1 && end > start) {
        try {
          return JSON.parse(raw.slice(start, end + 1)) as T;
        } catch {
          return null;
        }
      }
      return null;
    }
  }

  /**
   * Returns:
   * - `string` on success
   * - `null` on empty/blocked response (no retry needed)
   * - `undefined` on 404 / transient failure (eligible for fallback model)
   */
  private async callModel(
    model: string,
    options: GeminiGenerateOptions
  ): Promise<string | null | undefined> {
    const apiKey = config.GEMINI_API_KEY!.trim();
    const url = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(
      model
    )}:generateContent?key=${encodeURIComponent(apiKey)}`;

    const body = {
      systemInstruction: {
        parts: [{ text: options.systemInstruction }],
      },
      contents: [
        {
          role: 'user',
          parts: [{ text: options.prompt }],
        },
      ],
      generationConfig: {
        temperature: options.temperature ?? 0.75,
        maxOutputTokens: options.maxOutputTokens ?? 260,
        ...(options.responseMimeType ? { responseMimeType: options.responseMimeType } : {}),
      },
    };

    try {
      const response = await fetch(url, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
        signal: AbortSignal.timeout(14000),
      });

      const payload = (await response.json()) as GeminiResponsePayload;

      if (!response.ok) {
        logger.warn(`Gemini API error (${response.status}) on model ${model}:`, {
          status: payload.error?.status,
          message: payload.error?.message,
        });
        if (response.status === 404 || response.status === 503 || response.status === 429) {
          return undefined;
        }
        return null;
      }

      const text = payload.candidates?.[0]?.content?.parts
        ?.map((p) => p.text ?? '')
        .join('')
        .trim();

      return text && text.length > 0 ? text : null;
    } catch (error) {
      logger.warn(`Gemini fetch failed on model ${model}:`, {
        error: error instanceof Error ? error.message : String(error),
      });
      return undefined;
    }
  }
}

export const geminiService = new GeminiService();

import crypto from 'crypto';
import argon2 from 'argon2';
import jwt from 'jsonwebtoken';
import { OAuth2Client } from 'google-auth-library';
import { prisma } from '../../database/prisma';
import { config } from '../../config';
import {
  BadRequestError,
  ConflictError,
  NotFoundError,
  UnauthorizedError,
} from '../../common/errors/app-error';
import { logger } from '../../common/logger';
import { emailService } from '../../integrations/email/email.service';
import {
  RegisterInput,
  LoginInput,
  RefreshTokenInput,
  GoogleAuthInput,
} from './auth.schema';

const googleClient = new OAuth2Client();

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
  expiresIn: number;
  tokenType: string;
}

export interface UserSummary {
  id: string;
  email: string;
  name: string;
  firstName: string;
  fullName: string;
  avatarUrl: string | null;
  timezone: string;
  hasActiveJourney: boolean;
  activeJourneyId?: string | null;
  createdAt: Date;
}

function hashToken(raw: string): string {
  return crypto.createHash('sha256').update(raw).digest('hex');
}

function extractFirstName(fullName: string): string {
  const trimmed = fullName.trim();
  return trimmed.split(/\s+/)[0] || trimmed || 'Finisher';
}

export class AuthService {
  private generateTokens(userId: string, email: string, tokenId: string): AuthTokens {
    const accessToken = jwt.sign(
      { userId, email },
      config.JWT_ACCESS_SECRET,
      { expiresIn: config.JWT_ACCESS_EXPIRES_IN as any }
    );

    const refreshToken = jwt.sign(
      { userId, tokenId },
      config.JWT_REFRESH_SECRET,
      { expiresIn: config.JWT_REFRESH_EXPIRES_IN as any }
    );

    return {
      accessToken,
      refreshToken,
      expiresIn: 15 * 60,
      tokenType: 'Bearer',
    };
  }

  private async issueTokenPair(userId: string, email: string): Promise<AuthTokens> {
    const expiresAt = new Date();
    expiresAt.setDate(expiresAt.getDate() + 30);

    const tempHash = hashToken(`${userId}:${Date.now()}:${crypto.randomUUID()}`);
    const record = await prisma.refreshToken.create({
      data: {
        userId,
        tokenHash: tempHash,
        expiresAt,
      },
    });

    const tokens = this.generateTokens(userId, email, record.id);

    await prisma.refreshToken.update({
      where: { id: record.id },
      data: { tokenHash: hashToken(tokens.refreshToken) },
    });

    return tokens;
  }

  async register(input: RegisterInput): Promise<{ user: UserSummary; tokens: AuthTokens }> {
    const existing = await prisma.user.findUnique({
      where: { email: input.email },
    });

    if (existing) {
      throw new ConflictError('An account with this email already exists');
    }

    const hashedPassword = await argon2.hash(input.password);
    const fullName = input.fullName.trim();
    const firstName = extractFirstName(fullName);

    const user = await prisma.user.create({
      data: {
        email: input.email,
        passwordHash: hashedPassword,
        name: fullName,
        firstName,
        timezone: input.timezone || 'UTC',
        authProvider: 'EMAIL',
      },
    });

    const tokens = await this.issueTokenPair(user.id, user.email);
    logger.info(`User registered successfully: ${user.id}`);

    // Send welcome email asynchronously (non-blocking)
    emailService.sendWelcomeEmail(user.email, user.firstName).catch((err) => {
      logger.warn(`Welcome email failed for ${user.id}:`, err);
    });

    return {
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        firstName: user.firstName,
        fullName: user.name,
        avatarUrl: user.avatarUrl,
        timezone: user.timezone,
        hasActiveJourney: false,
        activeJourneyId: null,
        createdAt: user.createdAt,
      },
      tokens,
    };
  }

  async login(input: LoginInput): Promise<{ user: UserSummary; tokens: AuthTokens }> {
    const user = await prisma.user.findUnique({
      where: { email: input.email },
      include: {
        journeys: {
          where: { status: { in: ['ACTIVE', 'PAUSED'] } },
          select: { id: true },
          take: 1,
        },
      },
    });

    if (!user || !user.passwordHash) {
      throw new UnauthorizedError('Invalid email or password');
    }

    const validPassword = await argon2.verify(user.passwordHash, input.password);
    if (!validPassword) {
      throw new UnauthorizedError('Invalid email or password');
    }

    const tokens = await this.issueTokenPair(user.id, user.email);
    logger.info(`User logged in: ${user.id}`);

    const activeJourney = user.journeys[0];

    return {
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        firstName: user.firstName,
        fullName: user.name,
        avatarUrl: user.avatarUrl,
        timezone: user.timezone,
        hasActiveJourney: !!activeJourney,
        activeJourneyId: activeJourney?.id ?? null,
        createdAt: user.createdAt,
      },
      tokens,
    };
  }

  async refreshTokens(input: RefreshTokenInput): Promise<AuthTokens> {
    try {
      const payload = jwt.verify(input.refreshToken, config.JWT_REFRESH_SECRET) as {
        userId: string;
        tokenId: string;
      };

      const tokenRecord = await prisma.refreshToken.findUnique({
        where: { id: payload.tokenId },
        include: { user: true },
      });

      const now = new Date();
      if (
        !tokenRecord ||
        tokenRecord.revokedAt !== null ||
        tokenRecord.expiresAt < now ||
        tokenRecord.tokenHash !== hashToken(input.refreshToken)
      ) {
        if (tokenRecord?.revokedAt !== null && tokenRecord) {
          logger.warn(`Revoked refresh token reuse detected for user: ${tokenRecord.userId}`);
          await prisma.refreshToken.updateMany({
            where: { userId: tokenRecord.userId, revokedAt: null },
            data: { revokedAt: now },
          });
        }
        throw new UnauthorizedError('Invalid or expired refresh token');
      }

      // Revoke current token (rotation)
      await prisma.refreshToken.update({
        where: { id: tokenRecord.id },
        data: { revokedAt: now },
      });

      return this.issueTokenPair(tokenRecord.userId, tokenRecord.user.email);
    } catch (err: any) {
      if (err instanceof UnauthorizedError) throw err;
      throw new UnauthorizedError('Invalid or expired refresh token');
    }
  }

  async logout(userId: string, refreshToken?: string): Promise<void> {
    const now = new Date();
    if (refreshToken) {
      try {
        const payload = jwt.verify(refreshToken, config.JWT_REFRESH_SECRET) as { tokenId: string };
        await prisma.refreshToken.updateMany({
          where: { id: payload.tokenId, userId, revokedAt: null },
          data: { revokedAt: now },
        });
      } catch {
        // Best effort
      }
    } else {
      await prisma.refreshToken.updateMany({
        where: { userId, revokedAt: null },
        data: { revokedAt: now },
      });
    }
    logger.info(`User logged out: ${userId}`);
  }

  async googleAuth(input: GoogleAuthInput): Promise<{ user: UserSummary; tokens: AuthTokens }> {
    let email: string | undefined;
    let displayName: string | undefined;
    let avatarUrl: string | undefined;

    try {
      const ticket = await googleClient.verifyIdToken({
        idToken: input.idToken,
        ...(config.GOOGLE_CLIENT_ID ? { audience: config.GOOGLE_CLIENT_ID } : {}),
      });
      const payload = ticket.getPayload();
      if (!payload || !payload.email) {
        throw new BadRequestError('Invalid Google token: missing email');
      }
      email = payload.email.toLowerCase();
      displayName = payload.name || payload.email.split('@')[0];
      avatarUrl = payload.picture;
    } catch {
      if (config.NODE_ENV !== 'production' && input.idToken.startsWith('mock_')) {
        email = `mock_${input.idToken.replace('mock_', '')}@gmail.com`;
        displayName = 'Google User';
      } else {
        throw new UnauthorizedError('Invalid Google authentication token');
      }
    }

    let user = await prisma.user.findUnique({
      where: { email },
      include: {
        journeys: {
          where: { status: { in: ['ACTIVE', 'PAUSED'] } },
          select: { id: true },
          take: 1,
        },
      },
    });

    if (!user) {
      const name = (displayName || 'Google User').trim();
      user = await prisma.user.create({
        data: {
          email,
          name,
          firstName: extractFirstName(name),
          avatarUrl,
          authProvider: 'GOOGLE',
          emailVerified: true,
        },
        include: {
          journeys: {
            where: { status: { in: ['ACTIVE', 'PAUSED'] } },
            select: { id: true },
            take: 1,
          },
        },
      });
    } else if (avatarUrl && !user.avatarUrl) {
      user = await prisma.user.update({
        where: { id: user.id },
        data: { avatarUrl },
        include: {
          journeys: {
            where: { status: { in: ['ACTIVE', 'PAUSED'] } },
            select: { id: true },
            take: 1,
          },
        },
      });
    }

    const tokens = await this.issueTokenPair(user.id, user.email);
    const activeJourney = user.journeys[0];

    return {
      user: {
        id: user.id,
        email: user.email,
        name: user.name,
        firstName: user.firstName,
        fullName: user.name,
        avatarUrl: user.avatarUrl,
        timezone: user.timezone,
        hasActiveJourney: !!activeJourney,
        activeJourneyId: activeJourney?.id ?? null,
        createdAt: user.createdAt,
      },
      tokens,
    };
  }

  async getMe(userId: string): Promise<UserSummary> {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      include: {
        journeys: {
          where: { status: { in: ['ACTIVE', 'PAUSED'] } },
          select: { id: true },
          take: 1,
        },
      },
    });

    if (!user) {
      throw new NotFoundError('User not found');
    }

    const activeJourney = user.journeys[0];

    return {
      id: user.id,
      email: user.email,
      name: user.name,
      firstName: user.firstName,
      fullName: user.name,
      avatarUrl: user.avatarUrl,
      timezone: user.timezone,
      hasActiveJourney: !!activeJourney,
      activeJourneyId: activeJourney?.id ?? null,
      createdAt: user.createdAt,
    };
  }
}

export const authService = new AuthService();

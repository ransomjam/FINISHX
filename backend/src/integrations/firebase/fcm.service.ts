import admin from 'firebase-admin';
import { config } from '../../config';
import { logger } from '../../common/logger';
import { prisma } from '../../database/prisma';

export interface SendUserPushOptions {
  actionRoute?: string;
  data?: Record<string, string>;
  /** Skip sending if an identical title (or actionRoute) notification was sent within this many hours. */
  dedupeWindowHours?: number;
  dedupeByRoute?: boolean;
}

class FcmService {
  private initialized = false;

  constructor() {
    this.initialize();
  }

  private initialize(): void {
    if (this.initialized) return;

    if (
      config.FIREBASE_PROJECT_ID &&
      config.FIREBASE_CLIENT_EMAIL &&
      config.FIREBASE_PRIVATE_KEY
    ) {
      try {
        const privateKey = config.FIREBASE_PRIVATE_KEY.replace(/\\n/g, '\n');
        admin.initializeApp({
          credential: admin.credential.cert({
            projectId: config.FIREBASE_PROJECT_ID,
            clientEmail: config.FIREBASE_CLIENT_EMAIL,
            privateKey,
          }),
        });
        this.initialized = true;
        logger.info('Firebase Admin SDK initialized successfully');
      } catch (err) {
        logger.warn('Failed to initialize Firebase Admin SDK:', err);
      }
    } else {
      logger.info(
        'Firebase credentials not provided; FCM push notifications running in mock mode'
      );
    }
  }

  async sendPushNotification(
    tokens: string[],
    title: string,
    body: string,
    data?: Record<string, string>
  ): Promise<{ successCount: number; failureCount: number }> {
    const cleanTokens = Array.from(
      new Set((tokens || []).map((t) => t.trim()).filter((t) => t.length > 0))
    );
    if (cleanTokens.length === 0) {
      return { successCount: 0, failureCount: 0 };
    }

    if (!this.initialized) {
      logger.info(
        `[MOCK FCM] Sending push to ${cleanTokens.length} tokens: "${title}" - "${body}"`
      );
      return { successCount: cleanTokens.length, failureCount: 0 };
    }

    try {
      const response = await admin.messaging().sendEachForMulticast({
        tokens: cleanTokens,
        notification: {
          title,
          body,
        },
        data: data ?? {},
        android: {
          priority: 'high',
          notification: {
            channelId: 'finishx_high_importance',
            priority: 'high',
            sound: 'default',
            defaultSound: true,
          },
        },
        apns: {
          headers: {
            'apns-priority': '10',
          },
          payload: {
            aps: {
              sound: 'default',
              badge: 1,
            },
          },
        },
      });

      // Prune permanently invalid/unregistered FCM device tokens
      const staleTokens: string[] = [];
      response.responses.forEach((resp, idx) => {
        if (
          !resp.success &&
          (resp.error?.code === 'messaging/registration-token-not-registered' ||
            resp.error?.code === 'messaging/invalid-registration-token')
        ) {
          staleTokens.push(cleanTokens[idx]);
        }
      });

      if (staleTokens.length > 0) {
        await prisma.device
          .deleteMany({
            where: { deviceToken: { in: staleTokens } },
          })
          .catch(() => {});
      }

      logger.info(
        `FCM push sent: ${response.successCount} succeeded, ${response.failureCount} failed`
      );
      return {
        successCount: response.successCount,
        failureCount: response.failureCount,
      };
    } catch (error) {
      logger.error('Error sending FCM push notification:', error);
      return { successCount: 0, failureCount: cleanTokens.length };
    }
  }

  /**
   * Records a notification in PostgreSQL and immediately dispatches a
   * high-priority FCM push to all registered devices for [userId], respecting
   * optional deduplication windows.
   */
  async sendToUser(
    userId: string,
    title: string,
    body: string,
    options?: SendUserPushOptions
  ): Promise<boolean> {
    if (options?.dedupeWindowHours && options.dedupeWindowHours > 0) {
      const since = new Date(
        Date.now() - options.dedupeWindowHours * 60 * 60 * 1000
      );
      const existing = await prisma.notification.findFirst({
        where: {
          userId,
          createdAt: { gte: since },
          ...(options.dedupeByRoute && options.actionRoute
            ? { actionRoute: options.actionRoute }
            : { title }),
        },
        select: { id: true },
      });
      if (existing) return false;
    }

    await prisma.notification.create({
      data: {
        userId,
        title,
        body,
        actionRoute: options?.actionRoute,
      },
    });

    const devices = await prisma.device.findMany({
      where: { userId },
      select: { deviceToken: true },
    });
    const tokens = devices.map((d) => d.deviceToken);
    if (tokens.length > 0) {
      await this.sendPushNotification(tokens, title, body, {
        ...(options?.data ?? {}),
        ...(options?.actionRoute ? { route: options.actionRoute } : {}),
      });
    }

    return true;
  }
}

export const fcmService = new FcmService();

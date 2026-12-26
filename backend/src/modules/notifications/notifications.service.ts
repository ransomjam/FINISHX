import { prisma } from '../../database/prisma';
import { NotFoundError } from '../../common/errors/app-error';
import { RegisterDeviceInput } from './notifications.schema';
import { logger } from '../../common/logger';

export class NotificationsService {
  async listNotifications(userId: string) {
    return prisma.notification.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
  }

  async markAsRead(notificationId: string, userId: string) {
    const notification = await prisma.notification.findFirst({
      where: { id: notificationId, userId },
    });

    if (!notification) {
      throw new NotFoundError('Notification not found');
    }

    return prisma.notification.update({
      where: { id: notificationId },
      data: { isRead: true, readAt: new Date() },
    });
  }

  async registerDevice(userId: string, input: RegisterDeviceInput) {
    const device = await prisma.device.upsert({
      where: { deviceToken: input.token },
      update: {
        userId,
        platform: input.platform,
      },
      create: {
        userId,
        deviceToken: input.token,
        platform: input.platform,
      },
    });

    logger.info(`Registered device token for user ${userId} (${input.platform})`);
    return device;
  }
}

export const notificationsService = new NotificationsService();

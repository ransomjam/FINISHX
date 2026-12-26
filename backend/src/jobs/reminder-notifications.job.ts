import { prisma } from '../database/prisma';
import { logger } from '../common/logger';
import { fcmService } from '../integrations/firebase/fcm.service';

export async function runReminderNotifications(): Promise<number> {
  const now = new Date();
  const windowStart = new Date(now.getTime() + 10 * 60 * 1000);
  const windowEnd = new Date(now.getTime() + 25 * 60 * 1000);

  const sessions = await prisma.session.findMany({
    where: {
      status: 'SCHEDULED',
      scheduledDate: {
        gte: windowStart,
        lte: windowEnd,
      },
      journey: { status: 'ACTIVE' },
    },
    include: {
      journey: { select: { name: true } },
      user: {
        include: {
          devices: true,
        },
      },
    },
  });

  let sentCount = 0;

  for (const session of sessions) {
    try {
      const actionRoute = `/focus?sessionId=${session.id}`;
      const existingNotification = await prisma.notification.findFirst({
        where: {
          userId: session.userId,
          title: 'Upcoming Focus Session',
          actionRoute,
        },
      });

      if (existingNotification) continue;

      const title = 'Upcoming Focus Session';
      const body = `Your ${session.plannedDurationMinutes}m focus session for "${session.journey.name}" starts soon. Prepare your focus space!`;

      await prisma.notification.create({
        data: {
          userId: session.userId,
          title,
          body,
          actionRoute,
        },
      });

      const tokens = session.user.devices.map((d) => d.deviceToken);
      if (tokens.length > 0) {
        await fcmService.sendPushNotification(tokens, title, body, {
          sessionId: session.id,
          journeyId: session.journeyId,
        });
      }

      sentCount++;
    } catch (err) {
      logger.error(`Error sending reminder for session ${session.id}:`, err);
    }
  }

  logger.info(
    `Reminder job sent notifications for ${sentCount} upcoming sessions`
  );
  return sentCount;
}

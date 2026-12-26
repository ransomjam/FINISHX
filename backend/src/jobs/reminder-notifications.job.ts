import { prisma } from '../database/prisma';
import { logger } from '../common/logger';
import { fcmService } from '../integrations/firebase/fcm.service';

export async function runReminderNotifications(): Promise<number> {
  const now = new Date();
  const windowStart = new Date(now.getTime() + 5 * 60 * 1000);
  const windowEnd = new Date(now.getTime() + 30 * 60 * 1000);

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

  // 1. Pre-session push reminders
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
      const body = `"${session.journey.name}" starts soon. Show up and keep your streak alive.`;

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

  // 2. Daily engagement nudges for active users (keeps solo & new group members engaged)
  const twentyFourHoursAgo = new Date(now.getTime() - 24 * 60 * 60 * 1000);
  const fortyEightHoursAgo = new Date(now.getTime() - 48 * 60 * 60 * 1000);

  const activeJourneys = await prisma.journey.findMany({
    where: {
      status: 'ACTIVE',
      createdAt: { lte: twentyFourHoursAgo },
    },
    include: {
      user: {
        include: { devices: true },
      },
      sessions: {
        where: {
          status: 'COMPLETED',
          endedAt: { gte: fortyEightHoursAgo },
        },
        take: 1,
      },
    },
    take: 100,
  });

  for (const journey of activeJourneys) {
    try {
      // Skip if user already completed a session recently
      if (journey.sessions.length > 0) continue;

      // Max 1 engagement nudge every 24h
      const recentNudge = await prisma.notification.findFirst({
        where: {
          userId: journey.userId,
          title: 'Stay on Track',
          createdAt: { gte: twentyFourHoursAgo },
        },
      });
      if (recentNudge) continue;

      const title = 'Stay on Track';
      const body = `Ready for a quick step on "${journey.name}"? Open FinishX to stay consistent today.`;

      await prisma.notification.create({
        data: {
          userId: journey.userId,
          title,
          body,
          actionRoute: '/home',
        },
      });

      const tokens = journey.user.devices.map((d) => d.deviceToken);
      if (tokens.length > 0) {
        await fcmService.sendPushNotification(tokens, title, body, {
          journeyId: journey.id,
          type: 'engagement_nudge',
        });
      }

      sentCount++;
    } catch (err) {
      logger.error(`Error sending engagement nudge for journey ${journey.id}:`, err);
    }
  }

  logger.info(
    `Reminder job sent ${sentCount} push notifications (reminders + engagement nudges)`
  );
  return sentCount;
}

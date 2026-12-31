import { prisma } from '../database/prisma';
import { logger } from '../common/logger';
import { fcmService } from '../integrations/firebase/fcm.service';

export async function runMissedSessionsDetector(): Promise<number> {
  const cutoff = new Date(Date.now() - 3 * 60 * 60 * 1000);

  const missedSessions = await prisma.session.findMany({
    where: {
      status: 'SCHEDULED',
      scheduledDate: { lt: cutoff },
      journey: { status: 'ACTIVE' },
    },
    include: {
      journey: { select: { name: true } },
    },
  });

  let count = 0;

  for (const session of missedSessions) {
    try {
      await prisma.session.update({
        where: { id: session.id },
        data: { status: 'MISSED' },
      });

      await fcmService.sendToUser(
        session.userId,
        'Missed session? Catch up now',
        `You missed "${session.journey.name}", but you can still catch up before your next session!`,
        {
          actionRoute: '/home',
          dedupeWindowHours: 4,
          data: {
            sessionId: session.id,
            journeyId: session.journeyId,
            type: 'missed_session_catchup',
          },
        }
      );
      count++;
    } catch (err) {
      logger.error(`Failed to mark session ${session.id} as missed:`, err);
    }
  }

  // Send periodic catch-up reminders (every ~4h, up to 3 times) for recently missed
  // sessions until the user catches up or their next scheduled session begins.
  const recentWindow = new Date(Date.now() - 48 * 60 * 60 * 1000);
  const recentMissed = await prisma.session.findMany({
    where: {
      status: 'MISSED',
      scheduledDate: { gte: recentWindow },
      journey: { status: 'ACTIVE' },
    },
    include: {
      journey: { select: { name: true } },
    },
    orderBy: { scheduledDate: 'desc' },
    take: 30,
  });

  const seenUsers = new Set<string>();
  for (const missed of recentMissed) {
    if (seenUsers.has(missed.userId)) continue;
    seenUsers.add(missed.userId);
    try {
      const completedAfter = await prisma.session.findFirst({
        where: {
          journeyId: missed.journeyId,
          status: { in: ['COMPLETED', 'IN_PROGRESS'] },
          updatedAt: { gt: missed.updatedAt },
        },
        select: { id: true },
      });
      if (completedAfter) continue;

      await fcmService.sendToUser(
        missed.userId,
        'Time to catch up!',
        `Quick reminder: catch up on your missed "${missed.journey.name}" session before your next one starts.`,
        {
          actionRoute: '/home',
          dedupeWindowHours: 4,
          data: {
            sessionId: missed.id,
            journeyId: missed.journeyId,
            type: 'missed_session_catchup_reminder',
          },
        }
      );
    } catch (err) {
      logger.warn(`Failed catch-up reminder for session ${missed.id}:`, err);
    }
  }

  logger.info(`Missed sessions job processed: ${count} sessions marked as missed`);
  return count;
}

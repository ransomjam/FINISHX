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
        'Keep your momentum',
        `One missed session doesn't define "${session.journey.name}". Jump into your next session today.`,
        {
          actionRoute: '/home',
          dedupeWindowHours: 6,
          data: {
            sessionId: session.id,
            journeyId: session.journeyId,
            type: 'missed_session_recovery',
          },
        }
      );
      count++;
    } catch (err) {
      logger.error(`Failed to mark session ${session.id} as missed:`, err);
    }
  }

  logger.info(`Missed sessions job processed: ${count} sessions marked as missed`);
  return count;
}

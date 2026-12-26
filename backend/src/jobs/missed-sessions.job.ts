import { prisma } from '../database/prisma';
import { logger } from '../common/logger';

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
      await prisma.$transaction([
        prisma.session.update({
          where: { id: session.id },
          data: { status: 'MISSED' },
        }),
        prisma.notification.create({
          data: {
            userId: session.userId,
            title: 'Missed Focus Session',
            body: `One missed session doesn't define "${session.journey.name}". The next commitment is what matters.`,
            actionRoute: '/home',
          },
        }),
      ]);
      count++;
    } catch (err) {
      logger.error(`Failed to mark session ${session.id} as missed:`, err);
    }
  }

  logger.info(`Missed sessions job processed: ${count} sessions marked as missed`);
  return count;
}

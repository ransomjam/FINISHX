import { prisma } from '../database/prisma';
import { logger } from '../common/logger';
import { commitmentsService } from '../modules/commitments/commitments.service';
import { groupsService } from '../modules/groups/groups.service';
import { fcmService } from '../integrations/firebase/fcm.service';

export async function runJourneyActivator(): Promise<number> {
  const now = new Date();
  const scheduledJourneys = await prisma.journey.findMany({
    where: {
      status: 'SCHEDULED',
      startDate: { lte: now },
    },
  });

  let activatedCount = 0;

  for (const journey of scheduledJourneys) {
    try {
      const existingActive = await prisma.journey.findFirst({
        where: {
          userId: journey.userId,
          status: { in: ['ACTIVE', 'PAUSED'] },
          id: { not: journey.id },
        },
      });

      if (existingActive) {
        continue;
      }

      await prisma.journey.update({
        where: { id: journey.id },
        data: { status: 'ACTIVE' },
      });

      await groupsService.autoAssignGroup(
        journey.userId,
        journey.id,
        journey.category,
        journey.name
      );
      await commitmentsService.generateSessionsForJourney(journey.id);

      await fcmService.sendToUser(
        journey.userId,
        'Your journey begins today!',
        `"${journey.name}" is now active. Tap to start your first focus session.`,
        {
          actionRoute: '/home',
          dedupeWindowHours: 12,
          data: { journeyId: journey.id, type: 'journey_activated' },
        }
      );

      activatedCount++;
      logger.info(`Activated scheduled journey: ${journey.id} ("${journey.name}")`);
    } catch (err) {
      logger.error(`Failed to activate scheduled journey ${journey.id}:`, err);
    }
  }

  return activatedCount;
}

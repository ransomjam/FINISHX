import { prisma } from '../../database/prisma';
import { NotFoundError } from '../../common/errors/app-error';
import { logger } from '../../common/logger';
import { SubmitWeeklyReflectionInput } from './reflections.schema';

export class ReflectionsService {
  async submitWeeklyReflection(
    userId: string,
    input: SubmitWeeklyReflectionInput
  ) {
    const journey = await prisma.journey.findFirst({
      where: { id: input.journeyId, userId },
    });

    if (!journey) {
      throw new NotFoundError('Journey not found');
    }

    const now = new Date();
    const day = now.getDay();
    const diff = now.getDate() - day + (day === 0 ? -6 : 1);
    const weekStartDate = new Date(now);
    weekStartDate.setDate(diff);
    weekStartDate.setHours(0, 0, 0, 0);

    const reflection = await prisma.weeklyReflection.create({
      data: {
        journeyId: input.journeyId,
        userId,
        weekStartDate,
        completedCommitments: input.completedCommitments,
        biggestWin: input.biggestWin,
        biggestChallenge: input.biggestChallenge,
        nextWeekFocus: input.nextWeekFocus,
      },
    });

    if (journey.groupId) {
      const user = await prisma.user.findUnique({
        where: { id: userId },
        select: { name: true, firstName: true },
      });

      await prisma.feedActivity.create({
        data: {
          groupId: journey.groupId,
          userId,
          type: 'WEEKLY_COMMITMENT_COMPLETED',
          message: `${user?.firstName || user?.name || 'A member'} completed their weekly check-in.`,
          detailText: `Win: "${input.biggestWin}" | Next: "${input.nextWeekFocus}"`,
        },
      });
    }

    logger.info(
      `Weekly reflection submitted: ${reflection.id} for journey ${input.journeyId}`
    );
    return reflection;
  }

  async getReflectionsForJourney(journeyId: string, userId: string) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId },
    });

    if (!journey) {
      throw new NotFoundError('Journey not found');
    }

    return prisma.weeklyReflection.findMany({
      where: { journeyId },
      orderBy: { createdAt: 'desc' },
    });
  }
}

export const reflectionsService = new ReflectionsService();

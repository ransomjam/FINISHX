import { prisma } from '../../database/prisma';
import { NotFoundError } from '../../common/errors/app-error';
import { CreateUpdateInput } from './updates.schema';

export class UpdatesService {
  async createUpdate(userId: string, input: CreateUpdateInput) {
    const journey = await prisma.journey.findFirst({
      where: { id: input.journeyId, userId },
    });

    if (!journey) {
      throw new NotFoundError('Journey not found');
    }

    const title = (input.milestoneTitle || input.content).slice(0, 120);
    const update = await prisma.journeyUpdate.create({
      data: {
        journeyId: input.journeyId,
        userId,
        title,
        content: input.content,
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
          type: 'PROGRESS_SHARED',
          message: `${user?.firstName || user?.name || 'A member'} shared progress on their journey.`,
          detailText: input.content,
        },
      });
    }

    return update;
  }

  async listUpdatesForJourney(journeyId: string, userId: string) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId },
    });

    if (!journey) {
      throw new NotFoundError('Journey not found');
    }

    return prisma.journeyUpdate.findMany({
      where: { journeyId },
      orderBy: { createdAt: 'desc' },
    });
  }
}

export const updatesService = new UpdatesService();

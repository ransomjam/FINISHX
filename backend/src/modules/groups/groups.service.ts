import { JourneyCategory, ReactionType } from '@prisma/client';
import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';
import { NotFoundError } from '../../common/errors/app-error';

export class GroupsService {
  private formatCategoryName(category: JourneyCategory): string {
    switch (category) {
      case 'DATA_SCIENCE':
        return 'Data Science';
      case 'SOFTWARE_ENGINEERING':
        return 'Software Engineering';
      case 'CYBERSECURITY':
        return 'Cybersecurity';
      case 'PRODUCT_MANAGEMENT':
        return 'Product Management';
      case 'MARKETING':
        return 'Marketing';
      case 'ENTREPRENEURSHIP':
        return 'Entrepreneurship';
      case 'PERSONAL_DEVELOPMENT':
        return 'Personal Development';
      case 'LANGUAGES':
        return 'Languages';
      case 'FITNESS':
        return 'Fitness';
      default:
        return 'FinishX Focus';
    }
  }

  async autoAssignGroup(
    userId: string,
    journeyId: string,
    category: JourneyCategory
  ) {
    // Check if user is already a member of a group in this category
    const existingMembership = await prisma.groupMember.findFirst({
      where: {
        userId,
        group: { category },
      },
      include: { group: true },
    });

    if (existingMembership) {
      await prisma.journey.update({
        where: { id: journeyId },
        data: { groupId: existingMembership.groupId },
      });
      return existingMembership.group;
    }

    // Find an open group in this category with room for a new member
    const candidateGroups = await prisma.accountabilityGroup.findMany({
      where: { category },
      include: {
        _count: {
          select: { members: true },
        },
      },
    });

    let group = candidateGroups.find((g) => g._count.members < g.maxMembers);

    if (!group) {
      const groupCount = await prisma.accountabilityGroup.count({
        where: { category },
      });

      const prettyName = this.formatCategoryName(category);
      const created = await prisma.accountabilityGroup.create({
        data: {
          name: `${prettyName} Group #${groupCount + 1}`,
          category,
          league: 'FOUNDATION',
          healthScore: 85,
          maxMembers: 20,
        },
        include: {
          _count: { select: { members: true } },
        },
      });
      group = created;
      logger.info(`Created new accountability group: ${group.name} (${group.id})`);
    }

    await prisma.groupMember.upsert({
      where: {
        groupId_userId: {
          groupId: group.id,
          userId,
        },
      },
      update: {},
      create: {
        groupId: group.id,
        userId,
        role: 'MEMBER',
      },
    });

    await prisma.journey.update({
      where: { id: journeyId },
      data: { groupId: group.id },
    });

    const [user, journey] = await Promise.all([
      prisma.user.findUnique({
        where: { id: userId },
        select: { name: true, firstName: true },
      }),
      prisma.journey.findUnique({
        where: { id: journeyId },
        select: { name: true },
      }),
    ]);

    await prisma.feedActivity.create({
      data: {
        groupId: group.id,
        userId,
        type: 'PROGRESS_SHARED',
        message: `${user?.firstName || user?.name || 'A new member'} joined ${group.name}.`,
        detailText: `Starting journey: "${journey?.name || 'Personal Focus'}"`,
      },
    });

    logger.info(`Assigned user ${userId} to group ${group.id}`);
    return group;
  }

  async getGroupDetails(groupId: string, _userId: string) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      include: {
        members: {
          include: {
            user: {
              select: {
                id: true,
                name: true,
                firstName: true,
                avatarUrl: true,
              },
            },
          },
        },
        feed: {
          take: 25,
          orderBy: { createdAt: 'desc' },
          include: {
            user: {
              select: {
                id: true,
                name: true,
                firstName: true,
                avatarUrl: true,
              },
            },
            reactions: true,
          },
        },
      },
    });

    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    return group;
  }

  async addFeedReaction(
    activityId: string,
    userId: string,
    reactionType: ReactionType
  ) {
    const activity = await prisma.feedActivity.findUnique({
      where: { id: activityId },
    });

    if (!activity) {
      throw new NotFoundError('Feed activity not found');
    }

    const existing = await prisma.feedReaction.findUnique({
      where: {
        activityId_userId_type: {
          activityId,
          userId,
          type: reactionType,
        },
      },
    });

    if (existing) {
      await prisma.feedReaction.delete({
        where: { id: existing.id },
      });
      return { action: 'removed' };
    }

    const created = await prisma.feedReaction.create({
      data: {
        activityId,
        userId,
        type: reactionType,
      },
    });

    return { action: 'created', reaction: created };
  }
}

export const groupsService = new GroupsService();

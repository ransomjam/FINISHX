import { FeedActivityType, JourneyCategory, ReactionType } from '@prisma/client';
import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';
import { ForbiddenError, NotFoundError } from '../../common/errors/app-error';
import { fcmService } from '../../integrations/firebase/fcm.service';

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
        return 'Focus';
    }
  }

  async autoAssignGroup(
    userId: string,
    journeyId: string,
    category: JourneyCategory
  ) {
    // Prefer an existing active group the user is already in for this category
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
      return this.getGroupDetails(existingMembership.groupId, userId);
    }

    // Find an open active group in this category with the most active members (under maxMembers)
    const candidateGroups = await prisma.accountabilityGroup.findMany({
      where: { category, isPublic: true },
      include: {
        _count: {
          select: { members: true },
        },
      },
      orderBy: { createdAt: 'asc' },
    });

    let group = candidateGroups
      .filter((g) => g._count.members < g.maxMembers)
      .sort((a, b) => b._count.members - a._count.members)[0];

    if (!group) {
      const groupCount = await prisma.accountabilityGroup.count({
        where: { category },
      });

      const prettyName = this.formatCategoryName(category);
      const created = await prisma.accountabilityGroup.create({
        data: {
          name: `${prettyName} Group #${groupCount + 1}`,
          description: `Active ${prettyName.toLowerCase()} accountability circle on FinishX.`,
          category,
          league: 'FOUNDATION',
          healthScore: 100,
          maxMembers: 30,
          isPublic: true,
        },
        include: {
          _count: { select: { members: true } },
        },
      });
      group = created;
      logger.info(`Created new real accountability group: ${group.name} (${group.id})`);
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
        message: `${user?.firstName || user?.name || 'Member'} joined ${group.name}.`,
        detailText: journey?.name ? `Starting "${journey.name}"` : undefined,
      },
    });

    logger.info(`Assigned user ${userId} to real group ${group.id}`);
    return this.getGroupDetails(group.id, userId);
  }

  async getMyGroup(userId: string) {
    // Check user's active/paused journey's assigned group first
    const activeJourney = await prisma.journey.findFirst({
      where: {
        userId,
        status: { in: ['ACTIVE', 'PAUSED', 'SCHEDULED'] },
        groupId: { not: null },
      },
      select: { groupId: true },
      orderBy: { createdAt: 'desc' },
    });

    if (activeJourney?.groupId) {
      return this.getGroupDetails(activeJourney.groupId, userId);
    }

    // Fallback to most recent group membership
    const membership = await prisma.groupMember.findFirst({
      where: { userId },
      orderBy: { joinedAt: 'desc' },
      select: { groupId: true },
    });

    if (!membership) {
      return null;
    }

    return this.getGroupDetails(membership.groupId, userId);
  }

  async discoverGroups(
    userId: string,
    options?: { category?: JourneyCategory; search?: string }
  ) {
    const where: Record<string, unknown> = { isPublic: true };
    if (options?.category) {
      where.category = options.category;
    }
    if (options?.search && options.search.trim().length > 0) {
      where.OR = [
        { name: { contains: options.search.trim(), mode: 'insensitive' } },
        { description: { contains: options.search.trim(), mode: 'insensitive' } },
      ];
    }

    const groups = await prisma.accountabilityGroup.findMany({
      where,
      include: {
        members: {
          take: 8,
          orderBy: { joinedAt: 'asc' },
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
          take: 3,
          orderBy: { createdAt: 'desc' },
          include: {
            user: {
              select: { id: true, name: true, firstName: true, avatarUrl: true },
            },
            reactions: true,
          },
        },
        messages: {
          take: 3,
          orderBy: { createdAt: 'desc' },
          include: {
            user: {
              select: { id: true, name: true, firstName: true, avatarUrl: true },
            },
          },
        },
        _count: {
          select: { members: true, messages: true, feed: true },
        },
      },
      orderBy: [{ updatedAt: 'desc' }, { createdAt: 'desc' }],
      take: 40,
    });

    const userMemberships = await prisma.groupMember.findMany({
      where: { userId },
      select: { groupId: true },
    });
    const memberGroupIds = new Set(userMemberships.map((m) => m.groupId));

    return groups.map((g) => ({
      id: g.id,
      name: g.name,
      description: g.description,
      category: g.category,
      league: g.league,
      healthScore: g.healthScore,
      maxMembers: g.maxMembers,
      memberCount: g._count.members,
      messageCount: g._count.messages,
      activityCount: g._count.feed,
      isMember: memberGroupIds.has(g.id),
      members: g.members.map((m) => ({
        id: m.user.id,
        name: m.user.name,
        firstName: m.user.firstName,
        avatarUrl: m.user.avatarUrl,
        joinedAt: m.joinedAt,
        isCurrentUser: m.user.id === userId,
      })),
      recentFeed: g.feed.map((f) => this.serializeFeedActivity(f, userId)),
      recentMessages: g.messages
        .slice()
        .reverse()
        .map((m) => this.serializeMessage(m, userId)),
    }));
  }

  async getGroupDetails(groupId: string, userId: string) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      include: {
        members: {
          orderBy: { joinedAt: 'asc' },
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
          take: 40,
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
        messages: {
          take: 60,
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
          },
        },
        _count: {
          select: { members: true, messages: true, feed: true },
        },
      },
    });

    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    const isMember = group.members.some((m) => m.userId === userId);

    return {
      id: group.id,
      name: group.name,
      description: group.description,
      category: group.category,
      league: group.league,
      healthScore: group.healthScore,
      maxMembers: group.maxMembers,
      memberCount: group._count.members,
      messageCount: group._count.messages,
      activityCount: group._count.feed,
      isMember,
      members: group.members.map((m) => ({
        id: m.user.id,
        name: m.user.name,
        firstName: m.user.firstName,
        avatarUrl: m.user.avatarUrl,
        joinedAt: m.joinedAt,
        isCurrentUser: m.user.id === userId,
      })),
      feed: group.feed.map((f) => this.serializeFeedActivity(f, userId)),
      messages: group.messages
        .slice()
        .reverse()
        .map((m) => this.serializeMessage(m, userId)),
    };
  }

  async joinGroup(groupId: string, userId: string) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      include: { _count: { select: { members: true } } },
    });

    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    const existing = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId } },
    });

    if (!existing) {
      await prisma.groupMember.create({
        data: { groupId, userId, role: 'MEMBER' },
      });

      const user = await prisma.user.findUnique({
        where: { id: userId },
        select: { name: true, firstName: true },
      });

      await prisma.feedActivity.create({
        data: {
          groupId,
          userId,
          type: 'PROGRESS_SHARED',
          message: `${user?.firstName || user?.name || 'Member'} joined ${group.name}.`,
        },
      });
    }

    // Point user's active/paused journey to this joined group so it becomes their active space
    await prisma.journey.updateMany({
      where: {
        userId,
        status: { in: ['ACTIVE', 'PAUSED', 'SCHEDULED'] },
      },
      data: { groupId },
    });

    await prisma.accountabilityGroup.update({
      where: { id: groupId },
      data: { updatedAt: new Date() },
    });

    return this.getGroupDetails(groupId, userId);
  }

  async getGroupMessages(groupId: string, userId: string) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      select: { id: true, isPublic: true },
    });
    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    const messages = await prisma.groupMessage.findMany({
      where: { groupId },
      orderBy: { createdAt: 'asc' },
      take: 80,
      include: {
        user: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
      },
    });

    return messages.map((m) => this.serializeMessage(m, userId));
  }

  async sendGroupMessage(groupId: string, userId: string, content: string) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      include: {
        members: {
          include: {
            user: {
              include: { devices: true },
            },
          },
        },
      },
    });

    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    const isMember = group.members.some((m) => m.userId === userId);
    if (!isMember) {
      throw new ForbiddenError('Join this group first to send messages');
    }

    const created = await prisma.groupMessage.create({
      data: {
        groupId,
        userId,
        content: content.trim(),
      },
      include: {
        user: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
      },
    });

    await prisma.accountabilityGroup.update({
      where: { id: groupId },
      data: { updatedAt: new Date() },
    });

    // Notify other group members via FCM (non-blocking)
    const otherTokens = group.members
      .filter((m) => m.userId !== userId)
      .flatMap((m) => m.user.devices.map((d) => d.deviceToken));

    if (otherTokens.length > 0) {
      const senderName = created.user.firstName || created.user.name;
      fcmService
        .sendPushNotification(
          otherTokens,
          `${group.name}`,
          `${senderName}: ${created.content.slice(0, 120)}`,
          { groupId, type: 'group_message' }
        )
        .catch(() => {});
    }

    return this.serializeMessage(created, userId);
  }

  async createGroupActivity(
    groupId: string,
    userId: string,
    input: { type: FeedActivityType; message: string; detailText?: string }
  ) {
    const membership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId } },
    });
    if (!membership) {
      throw new ForbiddenError('Join this group to post activity');
    }

    const created = await prisma.feedActivity.create({
      data: {
        groupId,
        userId,
        type: input.type,
        message: input.message,
        detailText: input.detailText,
      },
      include: {
        user: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
        reactions: true,
      },
    });

    await prisma.accountabilityGroup.update({
      where: { id: groupId },
      data: { updatedAt: new Date() },
    });

    return this.serializeFeedActivity(created, userId);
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

  private serializeMessage(
    m: {
      id: string;
      groupId: string;
      userId: string;
      content: string;
      createdAt: Date;
      user: { id: string; name: string; firstName: string; avatarUrl: string | null };
    },
    currentUserId: string
  ) {
    return {
      id: m.id,
      groupId: m.groupId,
      userId: m.userId,
      senderName: m.user.name,
      senderFirstName: m.user.firstName,
      senderAvatarUrl: m.user.avatarUrl,
      content: m.content,
      createdAt: m.createdAt.toISOString(),
      isCurrentUser: m.userId === currentUserId,
    };
  }

  private serializeFeedActivity(
    f: {
      id: string;
      groupId: string;
      userId: string;
      type: FeedActivityType;
      message: string;
      detailText: string | null;
      createdAt: Date;
      user: { id: string; name: string; firstName: string; avatarUrl: string | null };
      reactions: { type: ReactionType; userId: string }[];
    },
    currentUserId: string
  ) {
    const types: ReactionType[] = ['APPLAUSE', 'FIRE', 'STRENGTH', 'CELEBRATION'];
    const reactions = types.map((t) => {
      const matching = f.reactions.filter((r) => r.type === t);
      return {
        type: t,
        count: matching.length,
        reactedByCurrentUser: matching.some((r) => r.userId === currentUserId),
      };
    });

    return {
      id: f.id,
      groupId: f.groupId,
      userId: f.userId,
      actorName: f.user.firstName || f.user.name,
      actorFullName: f.user.name,
      type: f.type,
      message: f.message,
      detailText: f.detailText,
      createdAt: f.createdAt.toISOString(),
      isCurrentUser: f.userId === currentUserId,
      reactions,
    };
  }
}

export const groupsService = new GroupsService();

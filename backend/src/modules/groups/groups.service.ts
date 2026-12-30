import { FeedActivityType, JourneyCategory, ReactionType } from '@prisma/client';
import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';
import { ForbiddenError, NotFoundError } from '../../common/errors/app-error';
import { fcmService } from '../../integrations/firebase/fcm.service';
import { aiCoachService } from '../ai-coach/ai-coach.service';
import { CreateGroupInput } from './groups.schema';

function inferCategoryFromText(text: string): JourneyCategory {
  const lower = text.toLowerCase();
  if (/(data|analytics|machine learning|ml\b|ai\b|sql|power bi|tableau|excel|statistics)/.test(lower)) {
    return 'DATA_SCIENCE';
  }
  if (/(code|coding|python|javascript|typescript|flutter|react|aws|cloud|dev|software|web|app|java|rust|golang|backend|frontend|programming)/.test(lower)) {
    return 'SOFTWARE_ENGINEERING';
  }
  if (/(cyber|security|network|ethical hack|pentest|soc\b|infosec|comptia)/.test(lower)) {
    return 'CYBERSECURITY';
  }
  if (/(product|pm\b|agile|scrum|ux\b|ui\b|design|figma)/.test(lower)) {
    return 'PRODUCT_MANAGEMENT';
  }
  if (/(marketing|seo|social media|brand|content|copywriting|ads|sales)/.test(lower)) {
    return 'MARKETING';
  }
  if (/(business|startup|founder|entrepreneur|agency|freelance|saas|finance|invest)/.test(lower)) {
    return 'ENTREPRENEURSHIP';
  }
  if (/(french|spanish|german|japanese|korean|arabic|english|chinese|mandarin|language|ielts|toefl)/.test(lower)) {
    return 'LANGUAGES';
  }
  if (/(gym|fitness|workout|run|running|walk|yoga|weight|exercise|health|swim|cycling|sleep)/.test(lower)) {
    return 'FITNESS';
  }
  if (/(book|read|write|study|exam|meditation|habit|morning|journal|focus|meeting|alarm|routine)/.test(lower)) {
    return 'PERSONAL_DEVELOPMENT';
  }
  return 'OTHER';
}

function extractKeywords(text: string): string[] {
  const stopWords = new Set([
    'a', 'an', 'the', 'to', 'of', 'in', 'on', 'for', 'my', 'and', 'or',
    'with', 'group', 'club', 'circle', 'learn', 'start', 'become', 'build',
    'daily', 'weekly', 'journey', 'course',
  ]);
  return text
    .toLowerCase()
    .replace(/[^a-z0-9\s]/g, ' ')
    .split(/\s+/)
    .filter((w) => w.length >= 3 && !stopWords.has(w));
}

function buildActivityGroupName(activityName: string): string {
  const cleaned = activityName.trim().replace(/\s+/g, ' ');
  if (!cleaned) return 'FinishX Focus Group';
  const words = cleaned.split(' ').slice(0, 4).join(' ');
  const titled = words.charAt(0).toUpperCase() + words.slice(1);
  return /group|club|circle/i.test(titled) ? titled : `${titled} Group`;
}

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

  /**
   * Lets any user create a public active group that immediately appears in
   * Explore Groups AND joins the auto-assignment pool for future members.
   */
  async createPublicGroup(userId: string, input: CreateGroupInput) {
    const cleanName = input.name.trim();
    const resolvedCategory =
      input.category ??
      inferCategoryFromText(`${cleanName} ${input.description ?? ''}`);

    const created = await prisma.accountabilityGroup.create({
      data: {
        name: cleanName,
        description:
          input.description?.trim() ||
          `Public ${this.formatCategoryName(resolvedCategory).toLowerCase()} accountability group.`,
        category: resolvedCategory,
        league: 'FOUNDATION',
        healthScore: 100,
        maxMembers: 30,
        isPublic: true,
      },
    });

    await prisma.groupMember.create({
      data: {
        groupId: created.id,
        userId,
        role: 'LEADER',
      },
    });

    // Link user's active journey to their newly created group
    await prisma.journey.updateMany({
      where: {
        userId,
        status: { in: ['ACTIVE', 'PAUSED', 'SCHEDULED'] },
      },
      data: { groupId: created.id },
    });

    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { name: true, firstName: true },
    });

    await prisma.feedActivity.create({
      data: {
        groupId: created.id,
        userId,
        type: 'PROGRESS_SHARED',
        message: `${user?.firstName || user?.name || 'Member'} created ${created.name}.`,
        detailText: created.description ?? undefined,
      },
    });

    logger.info(
      `User ${userId} created public group "${created.name}" (${created.id}, ${resolvedCategory})`
    );
    await aiCoachService.ensureCoachInGroup(created.id).catch(() => {});
    aiCoachService.onGroupReady(created.id, user?.firstName).catch(() => {});
    return this.getGroupDetails(created.id, userId);
  }

  /**
   * Automatically assigns a user to the best matching open PUBLIC group
   * (including user-created public groups!) by activity keywords first, then
   * category. If no matching group exists for a new activity, creates a new
   * public group automatically so future users doing that activity join it.
   */
  async autoAssignGroup(
    userId: string,
    journeyId: string,
    category: JourneyCategory,
    journeyName?: string
  ) {
    const resolvedJourneyName =
      journeyName ??
      (
        await prisma.journey.findUnique({
          where: { id: journeyId },
          select: { name: true },
        })
      )?.name ??
      '';

    // 1. Check if user is already a member of a matching group in this category
    const existingMembership = await prisma.groupMember.findFirst({
      where: {
        userId,
        group: { category, isPublic: true },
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

    // 2. Search ALL open public groups (including user-created public groups!)
    const publicGroups = await prisma.accountabilityGroup.findMany({
      where: { isPublic: true },
      include: {
        _count: { select: { members: true } },
      },
      orderBy: { updatedAt: 'desc' },
      take: 100,
    });

    const openGroups = publicGroups.filter(
      (g) => g._count.members < g.maxMembers
    );

    const keywords = extractKeywords(resolvedJourneyName);

    // 2a. First check keyword match across ANY public group (e.g. user-created "Python Club" or "5AM Alarm")
    let group = openGroups
      .map((g) => {
        const haystack = `${g.name} ${g.description ?? ''}`.toLowerCase();
        const hits = keywords.filter((kw) => haystack.includes(kw)).length;
        return { g, hits };
      })
      .filter((entry) => entry.hits > 0)
      .sort(
        (a, b) =>
          b.hits - a.hits || b.g._count.members - a.g._count.members
      )[0]?.g;

    // 2b. Otherwise match by category (still includes user-created public groups in that category!)
    if (!group && category !== 'OTHER') {
      group = openGroups
        .filter((g) => g.category === category)
        .sort((a, b) => b._count.members - a._count.members)[0];
    }

    // 3. No open group exists for this activity yet -> system creates a real public group automatically!
    if (!group) {
      let newGroupName: string;
      let description: string;

      if (category === 'OTHER' && resolvedJourneyName.trim().length >= 2) {
        newGroupName = buildActivityGroupName(resolvedJourneyName);
        description = `Public FinishX group for people working on "${resolvedJourneyName.trim()}".`;
      } else {
        const groupCount = await prisma.accountabilityGroup.count({
          where: { category },
        });
        const prettyName = this.formatCategoryName(category);
        newGroupName = `${prettyName} Group #${groupCount + 1}`;
        description = `Active ${prettyName.toLowerCase()} accountability circle on FinishX.`;
      }

      group = await prisma.accountabilityGroup.create({
        data: {
          name: newGroupName,
          description,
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
      logger.info(
        `Auto-created new public accountability group: ${group.name} (${group.id})`
      );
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

    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: { name: true, firstName: true },
    });

    const displayName = user?.firstName || user?.name || 'Member';

    await prisma.feedActivity.create({
      data: {
        groupId: group.id,
        userId,
        type: 'PROGRESS_SHARED',
        message: `${displayName} joined ${group.name}.`,
        detailText: resolvedJourneyName
          ? `Starting "${resolvedJourneyName}"`
          : undefined,
      },
    });

    // Notify existing group members that a real teammate just joined!
    this.notifyGroupMembers(
      group.id,
      userId,
      `New member in ${group.name}`,
      `${displayName} just joined your group${resolvedJourneyName ? ` working on "${resolvedJourneyName}"` : ''}. Say hello!`,
      { groupId: group.id, type: 'group_member_joined' }
    ).catch(() => {});

    logger.info(`Assigned user ${userId} to real public group ${group.id}`);
    await aiCoachService.ensureCoachInGroup(group.id).catch(() => {});
    aiCoachService.onGroupReady(group.id, displayName).catch(() => {});
    return this.getGroupDetails(group.id, userId);
  }

  async getMyGroup(userId: string) {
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
                isAi: true,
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
              select: { id: true, name: true, firstName: true, avatarUrl: true, isAi: true },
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
        isAi: Boolean(m.user.isAi),
      })),
      recentFeed: g.feed.map((f) => this.serializeFeedActivity(f, userId)),
      recentMessages: g.messages
        .slice()
        .reverse()
        .map((m) => this.serializeMessage(m, userId)),
    }));
  }

  async getGroupDetails(groupId: string, userId: string) {
    // Lazily ensure FinishX Coach is present in existing groups too
    await aiCoachService.ensureCoachInGroup(groupId).catch(() => {});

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
                isAi: true,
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
                isAi: true,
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

    // If an active group has no messages yet, trigger FinishX Coach's welcome spark asynchronously
    if (group._count.messages === 0 && isMember) {
      aiCoachService.onGroupReady(groupId).catch(() => {});
    }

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
        isAi: Boolean(m.user.isAi),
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
      const displayName = user?.firstName || user?.name || 'Member';

      await prisma.feedActivity.create({
        data: {
          groupId,
          userId,
          type: 'PROGRESS_SHARED',
          message: `${displayName} joined ${group.name}.`,
        },
      });

      this.notifyGroupMembers(
        groupId,
        userId,
        `New member in ${group.name}`,
        `${displayName} just joined your group. Say hello in chat!`,
        { groupId, type: 'group_member_joined' }
      ).catch(() => {});
    }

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
          select: { id: true, name: true, firstName: true, avatarUrl: true, isAi: true },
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
          select: { userId: true },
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
          select: { id: true, name: true, firstName: true, avatarUrl: true, isAi: true },
        },
      },
    });

    await prisma.accountabilityGroup.update({
      where: { id: groupId },
      data: { updatedAt: new Date() },
    });

    const senderName = created.user.firstName || created.user.name;
    this.notifyGroupMembers(
      groupId,
      userId,
      group.name,
      `${senderName}: ${created.content.slice(0, 120)}`,
      { groupId, type: 'group_message' }
    ).catch(() => {});

    // Trigger autonomous FinishX Coach evaluation asynchronously (zero added latency)
    aiCoachService
      .handleIncomingGroupMessage(groupId, userId, created.content)
      .catch(() => {});

    return this.serializeMessage(created, userId);
  }

  async createGroupActivity(
    groupId: string,
    userId: string,
    input: { type: FeedActivityType; message: string; detailText?: string }
  ) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      select: { id: true, name: true },
    });
    const membership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId } },
    });
    if (!group || !membership) {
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

    // Notify teammates when a member completes a session or shares progress!
    this.notifyGroupMembers(
      groupId,
      userId,
      group.name,
      input.message,
      { groupId, type: 'group_activity' }
    ).catch(() => {});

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

  private async notifyGroupMembers(
    groupId: string,
    excludeUserId: string,
    title: string,
    body: string,
    data: Record<string, string>
  ) {
    const members = await prisma.groupMember.findMany({
      where: {
        groupId,
        userId: { not: excludeUserId },
        user: { isAi: false },
      },
      include: {
        user: { include: { devices: { select: { deviceToken: true } } } },
      },
    });

    const tokens = members.flatMap((m) =>
      m.user.devices.map((d) => d.deviceToken)
    );
    if (tokens.length > 0) {
      await fcmService.sendPushNotification(tokens, title, body, {
        ...data,
        route: '/group',
      });
    }
  }

  private serializeMessage(
    m: {
      id: string;
      groupId: string;
      userId: string;
      content: string;
      createdAt: Date;
      user: {
        id: string;
        name: string;
        firstName: string;
        avatarUrl: string | null;
        isAi?: boolean;
      };
    },
    currentUserId: string
  ) {
    const senderIsAi = Boolean(m.user.isAi);
    return {
      id: m.id,
      groupId: m.groupId,
      userId: m.userId,
      senderName: m.user.name,
      senderFirstName: m.user.firstName,
      senderAvatarUrl: m.user.avatarUrl,
      senderIsAi,
      isAi: senderIsAi,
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

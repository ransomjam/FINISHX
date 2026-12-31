import { FeedActivityType, GroupTaskStatus, JourneyCategory, ReactionType } from '@prisma/client';
import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';
import { BadRequestError, ForbiddenError, NotFoundError } from '../../common/errors/app-error';
import { fcmService } from '../../integrations/firebase/fcm.service';
import { aiCoachService } from '../ai-coach/ai-coach.service';
import { CreateGroupInput, CreateGroupTaskInput } from './groups.schema';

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
    const cleanDescription = input.description?.trim() || null;
    const resolvedCategory =
      input.category ??
      inferCategoryFromText(`${cleanName} ${cleanDescription ?? ''}`);

    const isPublic = input.isPublic ?? true;
    const created = await prisma.accountabilityGroup.create({
      data: {
        name: cleanName,
        description: cleanDescription,
        category: resolvedCategory,
        league: 'FOUNDATION',
        healthScore: 100,
        maxMembers: 30,
        isPublic,
      },
    });

    await prisma.groupMember.create({
      data: {
        groupId: created.id,
        userId,
        role: 'LEADER',
      },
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
        detailText: cleanDescription ?? undefined,
      },
    });

    // Optional initial member invites by email or username
    if (input.memberIdentifiers && input.memberIdentifiers.length > 0) {
      for (const rawId of input.memberIdentifiers) {
        await this.addMemberByIdentifier(created.id, userId, rawId).catch(() => {});
      }
    }

    logger.info(
      `User ${userId} created public group "${created.name}" (${created.id}, ${resolvedCategory})`
    );
    await aiCoachService.ensureCoachInGroup(created.id).catch(() => {});
    aiCoachService
      .onGroupCreated(created.id, user?.firstName || user?.name || undefined)
      .catch(() => {});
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
    // Prefer the most recently joined/created group so custom groups open immediately
    // without overwriting unrelated personal journey group links.
    const latestMembership = await prisma.groupMember.findFirst({
      where: { userId },
      orderBy: { joinedAt: 'desc' },
      select: { groupId: true },
    });

    if (latestMembership) {
      return this.getGroupDetails(latestMembership.groupId, userId);
    }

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

    return null;
  }

  /**
   * Lists ALL groups the user belongs to (both public and private) so they can
   * choose which group to share journey updates to or switch between groups.
   */
  async getMyGroups(userId: string) {
    const memberships = await prisma.groupMember.findMany({
      where: { userId },
      orderBy: { joinedAt: 'desc' },
      include: {
        group: {
          include: {
            _count: { select: { members: true, messages: true, feed: true } },
          },
        },
      },
    });

    return memberships.map((m) => ({
      id: m.group.id,
      name: m.group.name,
      description: m.group.description,
      category: m.group.category,
      league: m.group.league,
      healthScore: m.group.healthScore,
      isPublic: m.group.isPublic,
      memberCount: m.group._count.members,
      messageCount: m.group._count.messages,
      activityCount: m.group._count.feed,
      isMember: true,
      isCurrentUserAdmin: m.role === 'LEADER',
    }));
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

  private async ensureGroupHasAdmin(groupId: string): Promise<void> {
    const existingLeader = await prisma.groupMember.findFirst({
      where: {
        groupId,
        role: 'LEADER',
        user: { isAi: false },
      },
      select: { id: true },
    });
    if (existingLeader) return;

    const earliestHuman = await prisma.groupMember.findFirst({
      where: {
        groupId,
        user: { isAi: false },
      },
      orderBy: { joinedAt: 'asc' },
      select: { id: true },
    });
    if (earliestHuman) {
      await prisma.groupMember.update({
        where: { id: earliestHuman.id },
        data: { role: 'LEADER' },
      });
    }
  }

  async getGroupDetails(groupId: string, userId: string) {
    // Always guarantee FinishX Coach is a member of this group
    try {
      await aiCoachService.ensureCoachInGroup(groupId);
    } catch (err) {
      logger.error(`Failed to ensure FinishX Coach in group ${groupId}:`, err);
    }

    await this.ensureGroupHasAdmin(groupId).catch(() => {});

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
        tasks: {
          take: 50,
          orderBy: [{ status: 'asc' }, { dueDate: 'asc' }, { createdAt: 'desc' }],
          include: {
            assignedTo: {
              select: { id: true, name: true, firstName: true, avatarUrl: true },
            },
            createdBy: {
              select: { id: true, name: true, firstName: true, avatarUrl: true },
            },
          },
        },
        _count: {
          select: { members: true, messages: true, feed: true, tasks: true },
        },
      },
    });

    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    const currentMembership = group.members.find((m) => m.userId === userId);
    const isMember = Boolean(currentMembership);
    const isCurrentUserAdmin = currentMembership?.role === 'LEADER';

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
      taskCount: group._count.tasks,
      isPublic: group.isPublic,
      isMember,
      isCurrentUserAdmin,
      members: group.members.map((m) => ({
        id: m.user.id,
        name: m.user.name,
        firstName: m.user.firstName,
        avatarUrl: m.user.avatarUrl,
        joinedAt: m.joinedAt,
        role: m.role,
        isAdmin: m.role === 'LEADER',
        isCurrentUser: m.user.id === userId,
        isAi: Boolean(m.user.isAi),
      })),
      feed: group.feed.map((f) => this.serializeFeedActivity(f, userId)),
      messages: group.messages
        .slice()
        .reverse()
        .map((m) => this.serializeMessage(m, userId)),
      tasks: group.tasks.map((t) => this.serializeTask(t, group.name, userId)),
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
    } else {
      // Bump joinedAt so switching back to a previously joined group surfaces it in getMyGroup
      await prisma.groupMember.update({
        where: { id: existing.id },
        data: { joinedAt: new Date() },
      });
    }

    await prisma.accountabilityGroup.update({
      where: { id: groupId },
      data: { updatedAt: new Date() },
    });

    return this.getGroupDetails(groupId, userId);
  }

  /**
   * Resolves a real FinishX user by email or username (name / firstName / email prefix).
   */
  private async findUserByIdentifier(rawIdentifier: string) {
    const cleaned = rawIdentifier.trim().replace(/^@+/, '');
    if (cleaned.length < 2) return null;

    // 1. Exact email match (case-insensitive)
    const byEmail = await prisma.user.findFirst({
      where: {
        isAi: false,
        email: { equals: cleaned, mode: 'insensitive' },
      },
      select: { id: true, name: true, firstName: true, email: true, avatarUrl: true },
    });
    if (byEmail) return byEmail;

    // 2. Exact full name or firstName match (case-insensitive)
    const byName = await prisma.user.findFirst({
      where: {
        isAi: false,
        OR: [
          { name: { equals: cleaned, mode: 'insensitive' } },
          { firstName: { equals: cleaned, mode: 'insensitive' } },
          { email: { startsWith: `${cleaned}@`, mode: 'insensitive' } },
        ],
      },
      select: { id: true, name: true, firstName: true, email: true, avatarUrl: true },
    });
    return byName;
  }

  /**
   * Adds an existing FinishX user to a group by email or username.
   */
  async addMemberByIdentifier(
    groupId: string,
    actorUserId: string,
    rawIdentifier: string
  ) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      include: { _count: { select: { members: true } } },
    });
    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    await this.ensureGroupHasAdmin(groupId).catch(() => {});

    const actorMembership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: actorUserId } },
    });
    if (!actorMembership) {
      throw new ForbiddenError('Join this group first to add members');
    }
    if (actorMembership.role !== 'LEADER') {
      throw new ForbiddenError('Only the group admin can add members');
    }

    const target = await this.findUserByIdentifier(rawIdentifier);
    if (!target) {
      throw new NotFoundError(
        `No FinishX user found matching "${rawIdentifier.trim()}". Ask them to sign up on FinishX first.`
      );
    }

    const existing = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: target.id } },
    });

    if (!existing) {
      if (group._count.members >= group.maxMembers) {
        throw new BadRequestError('This group is already at full capacity');
      }

      await prisma.groupMember.create({
        data: { groupId, userId: target.id, role: 'MEMBER' },
      });

      const actor = await prisma.user.findUnique({
        where: { id: actorUserId },
        select: { name: true, firstName: true },
      });
      const actorName = actor?.firstName || actor?.name || 'A member';
      const targetName = target.firstName || target.name;

      await prisma.feedActivity.create({
        data: {
          groupId,
          userId: actorUserId,
          type: 'PROGRESS_SHARED',
          message: `${actorName} added ${targetName} to ${group.name}.`,
        },
      });

      await prisma.accountabilityGroup.update({
        where: { id: groupId },
        data: { updatedAt: new Date() },
      });

      // Notify the added user directly via FCM push
      const targetDevices = await prisma.device.findMany({
        where: { userId: target.id },
        select: { deviceToken: true },
      });
      const tokens = targetDevices.map((d) => d.deviceToken);
      if (tokens.length > 0) {
        fcmService
          .sendPushNotification(
            tokens,
            `Added to ${group.name}`,
            `${actorName} added you to ${group.name}. Open the chat to join in!`,
            { groupId, type: 'group_member_added', route: '/group' }
          )
          .catch(() => {});
      }
    }

    const details = await this.getGroupDetails(groupId, actorUserId);
    return {
      ...details,
      addedMember: {
        id: target.id,
        name: target.name,
        firstName: target.firstName,
        email: target.email,
      },
    };
  }

  /**
   * Admin removes a human member from the group (FinishX Coach cannot be removed).
   */
  async removeMember(
    groupId: string,
    actorUserId: string,
    memberUserId: string
  ) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      select: { id: true, name: true },
    });
    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    await this.ensureGroupHasAdmin(groupId).catch(() => {});

    const actorMembership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: actorUserId } },
    });
    if (!actorMembership || actorMembership.role !== 'LEADER') {
      throw new ForbiddenError('Only the group admin can remove members');
    }

    if (memberUserId === actorUserId) {
      throw new BadRequestError('Admin cannot remove themselves. Delete the group instead.');
    }

    const targetMembership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: memberUserId } },
      include: { user: { select: { id: true, name: true, firstName: true, isAi: true } } },
    });
    if (!targetMembership) {
      throw new NotFoundError('Member not found in this group');
    }
    if (targetMembership.user.isAi) {
      throw new BadRequestError('FinishX Coach is part of every group and cannot be removed');
    }

    await prisma.groupMember.delete({
      where: { id: targetMembership.id },
    });

    // Unassign pending tasks in this group owned by the removed member
    await prisma.groupTask.updateMany({
      where: { groupId, assignedToId: memberUserId, status: 'PENDING' },
      data: { assignedToId: null },
    });

    const actor = await prisma.user.findUnique({
      where: { id: actorUserId },
      select: { name: true, firstName: true },
    });
    const actorName = actor?.firstName || actor?.name || 'Admin';
    const targetName = targetMembership.user.firstName || targetMembership.user.name;

    await prisma.feedActivity.create({
      data: {
        groupId,
        userId: actorUserId,
        type: 'PROGRESS_SHARED',
        message: `${actorName} removed ${targetName} from ${group.name}.`,
      },
    });

    return this.getGroupDetails(groupId, actorUserId);
  }

  /**
   * Admin deletes the entire group (cascades memberships, chat messages, tasks, and feed).
   */
  async deleteGroup(groupId: string, actorUserId: string) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      select: { id: true, name: true },
    });
    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    await this.ensureGroupHasAdmin(groupId).catch(() => {});

    const actorMembership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: actorUserId } },
    });
    if (!actorMembership || actorMembership.role !== 'LEADER') {
      throw new ForbiddenError('Only the group admin can delete this group');
    }

    await prisma.accountabilityGroup.delete({
      where: { id: groupId },
    });

    logger.info(`Admin ${actorUserId} deleted group "${group.name}" (${groupId})`);
    return { deleted: true, id: groupId };
  }

  /**
   * Lists all tasks assigned directly to the current user across all their groups
   * so assigned tasks automatically become part of their personal activities.
   */
  async getMyAssignedTasks(userId: string) {
    const tasks = await prisma.groupTask.findMany({
      where: { assignedToId: userId },
      orderBy: [{ status: 'asc' }, { dueDate: 'asc' }, { createdAt: 'desc' }],
      take: 40,
      include: {
        group: { select: { id: true, name: true } },
        assignedTo: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
        createdBy: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
      },
    });

    return tasks.map((t) => this.serializeTask(t, t.group.name, userId));
  }

  async getGroupTasks(groupId: string, userId: string) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      select: { id: true, name: true },
    });
    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    const tasks = await prisma.groupTask.findMany({
      where: { groupId },
      orderBy: [{ status: 'asc' }, { dueDate: 'asc' }, { createdAt: 'desc' }],
      take: 50,
      include: {
        assignedTo: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
        createdBy: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
      },
    });

    return tasks.map((t) => this.serializeTask(t, group.name, userId));
  }

  async createGroupTask(
    groupId: string,
    actorUserId: string,
    input: CreateGroupTaskInput
  ) {
    const group = await prisma.accountabilityGroup.findUnique({
      where: { id: groupId },
      select: { id: true, name: true },
    });
    if (!group) {
      throw new NotFoundError('Accountability group not found');
    }

    const actorMembership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: actorUserId } },
    });
    if (!actorMembership) {
      throw new ForbiddenError('Join this group first to create tasks');
    }

    let resolvedAssigneeId: string | null = input.assignedToUserId ?? null;
    if (!resolvedAssigneeId && input.assignedToIdentifier) {
      const target = await this.findUserByIdentifier(input.assignedToIdentifier);
      if (!target) {
        throw new NotFoundError(
          `No FinishX user found matching "${input.assignedToIdentifier}".`
        );
      }
      resolvedAssigneeId = target.id;
      // Ensure assignee is also a member of the group
      await prisma.groupMember.upsert({
        where: { groupId_userId: { groupId, userId: target.id } },
        update: {},
        create: { groupId, userId: target.id, role: 'MEMBER' },
      });
    } else if (resolvedAssigneeId) {
      const targetMember = await prisma.groupMember.findUnique({
        where: { groupId_userId: { groupId, userId: resolvedAssigneeId } },
        include: { user: { select: { isAi: true } } },
      });
      if (!targetMember || targetMember.user.isAi) {
        throw new BadRequestError('Assigned user must be a member of this group');
      }
    }

    const rawTitles =
      input.titles && input.titles.length > 0
        ? input.titles.map((t) => t.trim()).filter((t) => t.length >= 2)
        : input.title
          ? [input.title.trim()]
          : [];

    if (rawTitles.length === 0) {
      throw new BadRequestError('Provide at least one task title');
    }

    const dueDate = input.dueDate ? new Date(input.dueDate) : null;
    const createdList = [];
    for (const taskTitle of rawTitles) {
      const created = await prisma.groupTask.create({
        data: {
          groupId,
          title: taskTitle,
          description: input.description?.trim() || null,
          assignedToId: resolvedAssigneeId,
          createdById: actorUserId,
          dueDate,
          status: 'PENDING',
        },
        include: {
          assignedTo: {
            select: { id: true, name: true, firstName: true, avatarUrl: true },
          },
          createdBy: {
            select: { id: true, name: true, firstName: true, avatarUrl: true },
          },
        },
      });
      createdList.push(created);
    }

    const first = createdList[0];
    const creatorName = first.createdBy.firstName || first.createdBy.name;
    const assigneeName = first.assignedTo
      ? first.assignedTo.firstName || first.assignedTo.name
      : null;

    await prisma.feedActivity.create({
      data: {
        groupId,
        userId: actorUserId,
        type: 'PROGRESS_SHARED',
        message:
          createdList.length === 1
            ? assigneeName
              ? `${creatorName} assigned "${first.title}" to ${assigneeName}.`
              : `${creatorName} added task: "${first.title}".`
            : assigneeName
              ? `${creatorName} assigned ${createdList.length} tasks to ${assigneeName}.`
              : `${creatorName} added ${createdList.length} group tasks.`,
      },
    });

    await prisma.accountabilityGroup.update({
      where: { id: groupId },
      data: { updatedAt: new Date() },
    });

    // Push a single clean notification to the assignee so all tasks appear in their activities
    if (first.assignedToId && first.assignedToId !== actorUserId) {
      const devices = await prisma.device.findMany({
        where: { userId: first.assignedToId },
        select: { deviceToken: true },
      });
      const tokens = devices.map((d) => d.deviceToken);
      if (tokens.length > 0) {
        const pushTitle =
          createdList.length === 1
            ? `New task in ${group.name}`
            : `${createdList.length} new tasks in ${group.name}`;
        const pushBody =
          createdList.length === 1
            ? `${creatorName} assigned you: "${first.title}"`
            : `${creatorName} assigned you ${createdList.length} tasks: ${createdList
                .slice(0, 3)
                .map((c) => c.title)
                .join(', ')}`;
        fcmService
          .sendPushNotification(tokens, pushTitle, pushBody, {
            groupId,
            taskId: first.id,
            type: 'group_task_assigned',
            route: '/home',
          })
          .catch(() => {});
      }
    }

    const serialized = createdList.map((c) =>
      this.serializeTask(c, group.name, actorUserId)
    );
    return {
      ...serialized[0],
      tasks: serialized,
    };
  }

  async updateGroupTaskStatus(
    groupId: string,
    taskId: string,
    actorUserId: string,
    status: GroupTaskStatus
  ) {
    const task = await prisma.groupTask.findFirst({
      where: { id: taskId, groupId },
      include: { group: { select: { name: true } } },
    });
    if (!task) {
      throw new NotFoundError('Task not found');
    }

    const membership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: actorUserId } },
    });
    if (!membership) {
      throw new ForbiddenError('Only group members can update tasks');
    }

    const updated = await prisma.groupTask.update({
      where: { id: taskId },
      data: {
        status,
        completedAt: status === 'COMPLETED' ? new Date() : null,
      },
      include: {
        assignedTo: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
        createdBy: {
          select: { id: true, name: true, firstName: true, avatarUrl: true },
        },
      },
    });

    if (status === 'COMPLETED') {
      const actor = await prisma.user.findUnique({
        where: { id: actorUserId },
        select: { name: true, firstName: true },
      });
      const actorName = actor?.firstName || actor?.name || 'A member';

      await prisma.feedActivity.create({
        data: {
          groupId,
          userId: actorUserId,
          type: 'PROGRESS_SHARED',
          message: `${actorName} completed "${updated.title}".`,
        },
      });

      this.notifyGroupMembers(
        groupId,
        actorUserId,
        task.group.name,
        `${actorName} completed task: "${updated.title}"`,
        { groupId, taskId, type: 'group_task_completed' }
      ).catch(() => {});

      aiCoachService
        .onGroupTaskCompleted(groupId, actorUserId, updated.title)
        .catch(() => {});
    }

    return this.serializeTask(updated, task.group.name, actorUserId);
  }

  async deleteGroupTask(groupId: string, taskId: string, actorUserId: string) {
    const task = await prisma.groupTask.findFirst({
      where: { id: taskId, groupId },
    });
    if (!task) {
      throw new NotFoundError('Task not found');
    }

    const membership = await prisma.groupMember.findUnique({
      where: { groupId_userId: { groupId, userId: actorUserId } },
    });
    if (
      !membership ||
      (task.createdById !== actorUserId && membership.role !== 'LEADER')
    ) {
      throw new ForbiddenError('Only the task creator or group leader can delete this task');
    }

    await prisma.groupTask.delete({ where: { id: taskId } });
    return { deleted: true, id: taskId };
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
    const cleanPushContent = created.content
      .replace(/^\[\[reply:([^|\]]+)\|([^\]]*)\]\]\n?/, '')
      .trim();
    this.notifyGroupMembers(
      groupId,
      userId,
      group.name,
      `${senderName}: ${cleanPushContent.slice(0, 120)}`,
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

    // Notify ONLY OTHER teammates (never the actor themselves) when someone shares progress or completes a session!
    this.notifyGroupMembers(
      groupId,
      userId,
      group.name,
      input.detailText ? `${input.message} — "${input.detailText}"` : input.message,
      { groupId, type: 'group_activity' }
    ).catch(() => {});

    // FinishX Coach is automatically the first to tag (quote) and congratulate the member
    aiCoachService
      .onGroupActivityCreated(groupId, userId, input)
      .catch(() => {});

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

  private serializeTask(
    t: {
      id: string;
      groupId: string;
      title: string;
      description: string | null;
      assignedToId: string | null;
      createdById: string;
      dueDate: Date | null;
      status: GroupTaskStatus;
      completedAt: Date | null;
      createdAt: Date;
      assignedTo: { id: string; name: string; firstName: string; avatarUrl: string | null } | null;
      createdBy: { id: string; name: string; firstName: string; avatarUrl: string | null };
    },
    groupName: string,
    currentUserId: string
  ) {
    return {
      id: t.id,
      groupId: t.groupId,
      groupName,
      title: t.title,
      description: t.description,
      status: t.status,
      isCompleted: t.status === 'COMPLETED',
      assignedToId: t.assignedToId,
      assignedToName: t.assignedTo?.name ?? null,
      assignedToFirstName: t.assignedTo?.firstName ?? null,
      assignedToAvatarUrl: t.assignedTo?.avatarUrl ?? null,
      isAssignedToMe: t.assignedToId === currentUserId,
      createdById: t.createdById,
      createdByName: t.createdBy.firstName || t.createdBy.name,
      dueDate: t.dueDate ? t.dueDate.toISOString() : null,
      completedAt: t.completedAt ? t.completedAt.toISOString() : null,
      createdAt: t.createdAt.toISOString(),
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

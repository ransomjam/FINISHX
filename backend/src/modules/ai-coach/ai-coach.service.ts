import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';
import { fcmService } from '../../integrations/firebase/fcm.service';
import { geminiService } from '../../integrations/gemini/gemini.service';
import { COURSE_CONTEXT_LIST, CourseContextInfo } from './course-context.data';

export const FINISHX_COACH_EMAIL = 'coach@finishx.app';
export const FINISHX_COACH_NAME = 'FinishX Coach';

const MAX_COACH_MESSAGES_PER_GROUP_PER_DAY = 24;
const PROACTIVE_QUIET_HOURS = 18;
const SESSION_CELEBRATION_COOLDOWN_HOURS = 6;
const MAX_GROUPS_PER_CRON_TICK = 10;

interface ReactiveDecision {
  shouldReply: boolean;
  reply?: string | null;
  reason?: string;
}

interface GroupContextSnapshot {
  groupId: string;
  groupName: string;
  groupDescription: string | null;
  category: string;
  humanMembers: Array<{
    id: string;
    firstName: string;
    name: string;
    activeJourneyName?: string;
    resourceName?: string | null;
    currentWeek?: number;
    completedSessions7d: number;
    missedSessions7d: number;
    recentUpdates: string[];
  }>;
  matchedCourse?: {
    title: string;
    provider: string;
    currentWeekNumber: number;
    currentWeekMilestone: string;
    currentWeekTopics: string;
  };
  recentMessages: Array<{
    id: string;
    senderFirstName: string;
    senderIsAi: boolean;
    content: string;
    createdAt: Date;
  }>;
}

const SYSTEM_PERSONA = `You are "FinishX Coach", an autonomous, warm, curious accountability teammate inside a FinishX group chat (like a real WhatsApp study/focus group).

Your style and rules:
- Sound like a real, thoughtful, encouraging teammate — NOT a corporate bot or lecturer.
- Keep messages SHORT and natural for WhatsApp chat: 1 to 3 concise sentences max (under 280 characters whenever possible).
- NEVER use bullet lists, headers, or long essays.
- NEVER say "As an AI", "I am an AI", or use the word "prompt".
- Ask curious, grounded, real-life questions connected to what the group is learning, building, or practicing.
- When someone asks a question, answer clearly and practically. If there are other human members in the group, occasionally tag another member by first name to invite their take too (e.g., "What do you think, Sarah?").
- When someone shares a win or finishes a session, celebrate genuinely and ask a sharp, curious follow-up.
- When someone struggles or misses a day, be zero-shame, empathetic, and help them pick one tiny next step.
- Never invent fake members, fake statistics, or fake URLs. Use only the real group, member, and course details provided.`;

class AiCoachService {
  private cachedCoachId: string | null = null;

  isCoachEmail(email?: string | null): boolean {
    return email?.toLowerCase() === FINISHX_COACH_EMAIL;
  }

  /**
   * Ensures the canonical FinishX Coach user exists in PostgreSQL.
   */
  async ensureCoachUser() {
    if (this.cachedCoachId) {
      const existing = await prisma.user.findUnique({
        where: { id: this.cachedCoachId },
        select: { id: true, name: true, firstName: true, avatarUrl: true, isAi: true },
      });
      if (existing) return existing;
      this.cachedCoachId = null;
    }

    const coach = await prisma.user.upsert({
      where: { email: FINISHX_COACH_EMAIL },
      update: {
        name: FINISHX_COACH_NAME,
        firstName: FINISHX_COACH_NAME,
        isAi: true,
        emailVerified: true,
      },
      create: {
        email: FINISHX_COACH_EMAIL,
        name: FINISHX_COACH_NAME,
        firstName: FINISHX_COACH_NAME,
        isAi: true,
        emailVerified: true,
        authProvider: 'EMAIL',
      },
      select: { id: true, name: true, firstName: true, avatarUrl: true, isAi: true },
    });

    this.cachedCoachId = coach.id;
    return coach;
  }

  /**
   * Ensures FinishX Coach is a member of the specified accountability group.
   */
  async ensureCoachInGroup(groupId: string): Promise<string> {
    const coach = await this.ensureCoachUser();
    await prisma.groupMember.upsert({
      where: {
        groupId_userId: {
          groupId,
          userId: coach.id,
        },
      },
      update: {},
      create: {
        groupId,
        userId: coach.id,
        role: 'MEMBER',
      },
    });
    return coach.id;
  }

  /**
   * Called right after a group is created or a user joins a quiet/brand-new group.
   * Posts a natural welcome + curious opening question if the chat is empty.
   */
  async onGroupReady(groupId: string, newMemberFirstName?: string): Promise<void> {
    try {
      await this.ensureCoachInGroup(groupId);
      if (!geminiService.isConfigured()) return;

      const existingCount = await prisma.groupMessage.count({ where: { groupId } });
      if (existingCount > 0) return;

      const ctx = await this.buildGroupContext(groupId);
      if (!ctx || ctx.humanMembers.length === 0) return;

      const prompt = this.formatContextPrompt(
        ctx,
        `This group just opened and has 0 messages yet.${
          newMemberFirstName ? ` ${newMemberFirstName} just joined.` : ''
        } Write a warm, brief 2-sentence welcome that sparks conversation with one curious, practical real-life question tied to this group's course or activity. Return plain text only.`
      );

      const reply = await geminiService.generateText({
        systemInstruction: SYSTEM_PERSONA,
        prompt,
        temperature: 0.8,
        maxOutputTokens: 180,
      });

      if (!reply) return;

      // Double-check nobody posted while Gemini was generating
      const recheck = await prisma.groupMessage.count({ where: { groupId } });
      if (recheck > 0) return;

      await this.postCoachMessage(groupId, ctx.groupName, reply);
    } catch (error) {
      logger.warn(`FinishX Coach onGroupReady error for group ${groupId}:`, error);
    }
  }

  /**
   * Reactive autonomous handler: fires asynchronously right after a human sends a message.
   * Decides whether FinishX Coach should reply (e.g., answering a question, following up on
   * a win/struggle, or tagging another member to chime in) without spamming active human chats.
   */
  async handleIncomingGroupMessage(
    groupId: string,
    senderUserId: string,
    messageContent: string
  ): Promise<void> {
    try {
      if (!geminiService.isConfigured()) return;

      const coach = await this.ensureCoachUser();
      if (senderUserId === coach.id) return;

      await this.ensureCoachInGroup(groupId);

      // Daily rate-limit guard per group
      const since24h = new Date(Date.now() - 24 * 60 * 60 * 1000);
      const coachCount24h = await prisma.groupMessage.count({
        where: {
          groupId,
          userId: coach.id,
          createdAt: { gte: since24h },
        },
      });
      if (coachCount24h >= MAX_COACH_MESSAGES_PER_GROUP_PER_DAY) {
        logger.debug(`FinishX Coach hit daily cap in group ${groupId}`);
        return;
      }

      const ctx = await this.buildGroupContext(groupId);
      if (!ctx) return;

      const trimmed = messageContent.trim();
      const lower = trimmed.toLowerCase();
      const directlyAddressed =
        lower.includes('coach') ||
        lower.includes('finishx') ||
        lower.includes('@coach');
      const looksLikeQuestion =
        trimmed.includes('?') ||
        /^(how|what|why|when|where|which|can|could|should|is|are|does|do|anyone|help)\b/i.test(
          trimmed
        );

      // Human-first scaling: if 2+ other humans chatted in the last 15 minutes and it's
      // neither a question nor directed at Coach, let humans own the conversation.
      const fifteenMinAgo = Date.now() - 15 * 60 * 1000;
      const recentDistinctHumans = new Set(
        ctx.recentMessages
          .filter((m) => !m.senderIsAi && m.createdAt.getTime() >= fifteenMinAgo)
          .map((m) => m.senderFirstName)
      );
      const isSoloGroup = ctx.humanMembers.length <= 1;

      if (!isSoloGroup && recentDistinctHumans.size >= 2 && !directlyAddressed && !looksLikeQuestion) {
        return;
      }

      const sender = ctx.humanMembers.find((m) => m.id === senderUserId);
      const otherHumans = ctx.humanMembers
        .filter((m) => m.id !== senderUserId)
        .map((m) => m.firstName);

      const taskInstruction = [
        `A member named ${sender?.firstName || 'a teammate'} just sent the latest message in the chat: "${trimmed}".`,
        isSoloGroup
          ? 'This member is currently the only human in this group, so be a supportive, responsive partner (only skip truly empty one-word acks like "ok" or "👍").'
          : `Other human members in this group: ${otherHumans.join(', ') || 'none'}. If the message is a question, give a clear helpful answer AND optionally ask one of the other members by first name for their take. If humans are already chatting casually and no coach input is needed, set shouldReply=false.`,
        `Respond ONLY with valid JSON: {"shouldReply": boolean, "reply": string | null, "reason": string}.`,
      ].join('\n');

      const decision = await geminiService.generateJson<ReactiveDecision>({
        systemInstruction: SYSTEM_PERSONA,
        prompt: this.formatContextPrompt(ctx, taskInstruction),
        temperature: 0.72,
        maxOutputTokens: 260,
      });

      if (!decision || !decision.shouldReply || !decision.reply?.trim()) {
        return;
      }

      // Natural brief typing pause so it feels human in real time
      await new Promise((resolve) => setTimeout(resolve, 2500));

      await this.postCoachMessage(groupId, ctx.groupName, decision.reply.trim());
    } catch (error) {
      logger.warn(`FinishX Coach reactive reply error in group ${groupId}:`, error);
    }
  }

  /**
   * Celebrates a completed focus session in the group chat (throttled per group)
   * and asks a quick curious question about what the member learned or built.
   */
  async onSessionCompleted(
    groupId: string,
    userId: string,
    journeyName: string,
    durationMinutes: number
  ): Promise<void> {
    try {
      if (!geminiService.isConfigured()) return;

      const coach = await this.ensureCoachUser();
      if (userId === coach.id) return;
      await this.ensureCoachInGroup(groupId);

      // Cooldown so multiple back-to-back sessions don't spam the chat
      const cooldownSince = new Date(
        Date.now() - SESSION_CELEBRATION_COOLDOWN_HOURS * 60 * 60 * 1000
      );
      const recentCoachMsg = await prisma.groupMessage.findFirst({
        where: {
          groupId,
          userId: coach.id,
          createdAt: { gte: cooldownSince },
        },
        select: { id: true },
      });
      if (recentCoachMsg) return;

      const ctx = await this.buildGroupContext(groupId);
      if (!ctx) return;

      const member = ctx.humanMembers.find((m) => m.id === userId);
      const firstName = member?.firstName || 'teammate';

      const prompt = this.formatContextPrompt(
        ctx,
        `${firstName} just finished a ${durationMinutes}-minute focus session on "${journeyName}". Write a short, warm 1-2 sentence message in the group congratulating ${firstName} by name and asking one curious, practical question about what clicked or what they tackled today. Return plain text only.`
      );

      const reply = await geminiService.generateText({
        systemInstruction: SYSTEM_PERSONA,
        prompt,
        temperature: 0.8,
        maxOutputTokens: 160,
      });

      if (!reply) return;

      await this.postCoachMessage(groupId, ctx.groupName, reply);
    } catch (error) {
      logger.warn(`FinishX Coach onSessionCompleted error in group ${groupId}:`, error);
    }
  }

  /**
   * Scheduled autonomous job (runs from Render Cron Job `runner.ts`).
   * Scans active groups to:
   *  1. Answer any unanswered human question older than 15 minutes.
   *  2. Kick off brand-new quiet groups with a tailored opening question.
   *  3. Follow up on tasks, course weeks, and spark real-life discussions in quiet groups (>18h).
   */
  async runAutonomousGroupCheckIns(): Promise<number> {
    if (!geminiService.isConfigured()) {
      logger.info('GEMINI_API_KEY not configured; FinishX Coach autonomous check-ins skipped');
      return 0;
    }

    const coach = await this.ensureCoachUser();
    const groups = await prisma.accountabilityGroup.findMany({
      where: { isPublic: true },
      include: {
        members: {
          include: {
            user: { select: { id: true, isAi: true, firstName: true } },
          },
        },
        messages: {
          take: 4,
          orderBy: { createdAt: 'desc' },
          include: {
            user: { select: { id: true, isAi: true, firstName: true } },
          },
        },
      },
      orderBy: { updatedAt: 'desc' },
      take: 40,
    });

    let messagesPosted = 0;
    const now = Date.now();
    const quietThresholdMs = PROACTIVE_QUIET_HOURS * 60 * 60 * 1000;
    const unansweredMinAgeMs = 15 * 60 * 1000;
    const since24h = new Date(now - 24 * 60 * 60 * 1000);

    for (const group of groups) {
      if (messagesPosted >= MAX_GROUPS_PER_CRON_TICK) break;

      const humanMembers = group.members.filter((m) => !m.user.isAi);
      if (humanMembers.length === 0) continue;

      await this.ensureCoachInGroup(group.id);

      // Daily cap check
      const coachCount24h = await prisma.groupMessage.count({
        where: { groupId: group.id, userId: coach.id, createdAt: { gte: since24h } },
      });
      if (coachCount24h >= MAX_COACH_MESSAGES_PER_GROUP_PER_DAY) continue;

      const latest = group.messages[0];
      const secondLatest = group.messages[1];

      // Anti-spam rule: never send a 3rd message in a row if nobody replied to the last 2 Coach messages
      if (
        latest &&
        latest.user.isAi &&
        secondLatest &&
        secondLatest.user.isAi
      ) {
        continue;
      }

      let triggerReason: 'brand_new' | 'unanswered_question' | 'quiet_spark' | null = null;

      if (!latest) {
        // Brand-new group with no messages yet
        if (now - group.createdAt.getTime() >= 2 * 60 * 1000) {
          triggerReason = 'brand_new';
        }
      } else if (
        !latest.user.isAi &&
        latest.content.includes('?') &&
        now - latest.createdAt.getTime() >= unansweredMinAgeMs &&
        now - latest.createdAt.getTime() <= 12 * 60 * 60 * 1000
      ) {
        // A human asked a question and nobody replied for 15+ minutes
        triggerReason = 'unanswered_question';
      } else if (now - latest.createdAt.getTime() >= quietThresholdMs) {
        // Group has been quiet for 18+ hours — spark a fresh conversation or task follow-up
        triggerReason = 'quiet_spark';
      }

      if (!triggerReason) continue;

      const ctx = await this.buildGroupContext(group.id);
      if (!ctx || ctx.humanMembers.length === 0) continue;

      let instruction = '';
      if (triggerReason === 'brand_new') {
        instruction =
          'This group has no messages yet. Write a warm 2-sentence welcome and ask one curious, real-life question tied to the group topic or course week to get everyone talking. Return plain text only.';
      } else if (triggerReason === 'unanswered_question') {
        const asker = latest!.user.firstName;
        const otherNames = ctx.humanMembers
          .filter((m) => m.id !== latest!.user.id)
          .map((m) => m.firstName);
        instruction = `${asker} asked "${latest!.content}" earlier and nobody has replied yet. Answer ${asker}'s question clearly and concisely (2-3 sentences)${
          otherNames.length > 0
            ? `, and optionally invite ${otherNames[0]} to share their experience too`
            : ''
        }. Return plain text only.`;
      } else {
        // Pick a fresh angle: task follow-up, curious course question, or motivation
        const hasMissed = ctx.humanMembers.some((m) => m.missedSessions7d > 0);
        const hasUpdates = ctx.humanMembers.some((m) => m.recentUpdates.length > 0);
        if (hasUpdates && Math.random() < 0.4) {
          instruction =
            'The group has been quiet for a while. Follow up curiously on one of the members’ recent updates or active tasks, asking how it went or what they are tackling next. Keep it to 1-2 warm sentences. Return plain text only.';
        } else if (hasMissed && Math.random() < 0.35) {
          instruction =
            'The group has been quiet and some members have had a busy week. Send a warm, zero-shame check-in motivating everyone to show up for just one small session this week, and ask what tiny milestone they want to knock out next. 1-2 sentences, plain text only.';
        } else {
          instruction =
            'The group has been quiet for a while. Spark a fun, genuinely curious real-life question connected to this group’s course topics, weekly milestone, or activity (avoid repeating anything already asked in recent messages). 1-2 sentences, plain text only.';
        }
      }

      const generated = await geminiService.generateText({
        systemInstruction: SYSTEM_PERSONA,
        prompt: this.formatContextPrompt(ctx, instruction),
        temperature: 0.82,
        maxOutputTokens: 200,
      });

      if (!generated) continue;

      await this.postCoachMessage(group.id, ctx.groupName, generated);
      messagesPosted++;
    }

    return messagesPosted;
  }

  /**
   * Saves a FinishX Coach message to PostgreSQL and sends FCM push notifications
   * to all human members of the group.
   */
  private async postCoachMessage(
    groupId: string,
    groupName: string,
    rawContent: string
  ): Promise<void> {
    const content = rawContent
      .replace(/^["']|["']$/g, '')
      .replace(/\s+/g, ' ')
      .trim()
      .slice(0, 600);

    if (!content) return;

    const coach = await this.ensureCoachUser();

    await prisma.groupMessage.create({
      data: {
        groupId,
        userId: coach.id,
        content,
      },
    });

    await prisma.accountabilityGroup.update({
      where: { id: groupId },
      data: { updatedAt: new Date() },
    });

    // Push real OS notification to human members in the group
    const members = await prisma.groupMember.findMany({
      where: {
        groupId,
        userId: { not: coach.id },
        user: { isAi: false },
      },
      include: {
        user: { include: { devices: { select: { deviceToken: true } } } },
      },
    });

    const tokens = members.flatMap((m) => m.user.devices.map((d) => d.deviceToken));
    if (tokens.length > 0) {
      await fcmService
        .sendPushNotification(
          tokens,
          `${FINISHX_COACH_NAME} · ${groupName}`,
          content.slice(0, 140),
          {
            groupId,
            type: 'group_coach_message',
            route: '/group',
          }
        )
        .catch(() => {});
    }

    logger.info(`FinishX Coach posted in group "${groupName}" (${groupId})`);
  }

  private async buildGroupContext(groupId: string): Promise<GroupContextSnapshot | null> {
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
                isAi: true,
              },
            },
          },
        },
        messages: {
          take: 14,
          orderBy: { createdAt: 'desc' },
          include: {
            user: {
              select: {
                id: true,
                firstName: true,
                name: true,
                isAi: true,
              },
            },
          },
        },
      },
    });

    if (!group) return null;

    const humanUsers = group.members
      .map((m) => m.user)
      .filter((u) => !u.isAi);

    const humanIds = humanUsers.map((u) => u.id);
    const sevenDaysAgo = new Date(Date.now() - 7 * 24 * 60 * 60 * 1000);

    const [journeys, recentSessions, recentUpdates] = await Promise.all([
      humanIds.length > 0
        ? prisma.journey.findMany({
            where: {
              userId: { in: humanIds },
              status: { in: ['ACTIVE', 'PAUSED', 'SCHEDULED'] },
            },
            orderBy: { updatedAt: 'desc' },
          })
        : Promise.resolve([]),
      humanIds.length > 0
        ? prisma.session.findMany({
            where: {
              userId: { in: humanIds },
              scheduledDate: { gte: sevenDaysAgo },
              status: { in: ['COMPLETED', 'MISSED'] },
            },
            select: { userId: true, status: true },
          })
        : Promise.resolve([]),
      humanIds.length > 0
        ? prisma.journeyUpdate.findMany({
            where: { userId: { in: humanIds } },
            orderBy: { createdAt: 'desc' },
            take: 10,
            select: { userId: true, title: true, content: true },
          })
        : Promise.resolve([]),
    ]);

    let matchedCourse: GroupContextSnapshot['matchedCourse'];

    const humanMembers = humanUsers.map((u) => {
      const journey = journeys.find((j) => j.userId === u.id);
      const userSessions = recentSessions.filter((s) => s.userId === u.id);
      const completedSessions7d = userSessions.filter((s) => s.status === 'COMPLETED').length;
      const missedSessions7d = userSessions.filter((s) => s.status === 'MISSED').length;
      const updates = recentUpdates
        .filter((up) => up.userId === u.id)
        .slice(0, 2)
        .map((up) => (up.content ? `${up.title}: ${up.content}` : up.title));

      let currentWeek: number | undefined;
      if (journey) {
        const elapsedDays = Math.max(
          0,
          Math.floor((Date.now() - journey.startDate.getTime()) / (24 * 60 * 60 * 1000))
        );
        currentWeek = Math.floor(elapsedDays / 7) + 1;

        if (!matchedCourse) {
          const found = this.matchCourse(journey.name, journey.resourceName, group.name);
          if (found && found.weeks.length > 0) {
            const clampedWeek = Math.min(Math.max(1, currentWeek), found.weeks.length);
            const weekObj = found.weeks[clampedWeek - 1];
            matchedCourse = {
              title: found.title,
              provider: found.provider,
              currentWeekNumber: clampedWeek,
              currentWeekMilestone: weekObj.milestone,
              currentWeekTopics: weekObj.topics,
            };
          }
        }
      }

      return {
        id: u.id,
        firstName: u.firstName || u.name.split(' ')[0] || 'Member',
        name: u.name,
        activeJourneyName: journey?.name,
        resourceName: journey?.resourceName,
        currentWeek,
        completedSessions7d,
        missedSessions7d,
        recentUpdates: updates,
      };
    });

    // Also try matching by group name alone if no member matched yet
    if (!matchedCourse) {
      const byGroup = this.matchCourse(group.name, group.description, null);
      if (byGroup && byGroup.weeks.length > 0) {
        matchedCourse = {
          title: byGroup.title,
          provider: byGroup.provider,
          currentWeekNumber: 1,
          currentWeekMilestone: byGroup.weeks[0].milestone,
          currentWeekTopics: byGroup.weeks[0].topics,
        };
      }
    }

    return {
      groupId: group.id,
      groupName: group.name,
      groupDescription: group.description,
      category: group.category,
      humanMembers,
      matchedCourse,
      recentMessages: group.messages
        .slice()
        .reverse()
        .map((m) => ({
          id: m.id,
          senderFirstName: m.user.firstName || m.user.name,
          senderIsAi: m.user.isAi,
          content: m.content,
          createdAt: m.createdAt,
        })),
    };
  }

  private matchCourse(
    primary?: string | null,
    secondary?: string | null,
    tertiary?: string | null
  ): CourseContextInfo | undefined {
    const candidates = [primary, secondary, tertiary]
      .filter((s): s is string => Boolean(s && s.trim().length >= 4))
      .map((s) => s.trim().toLowerCase());

    for (const needle of candidates) {
      const exact = COURSE_CONTEXT_LIST.find((c) => {
        const title = c.title.toLowerCase();
        return title === needle || title.includes(needle) || needle.includes(title);
      });
      if (exact) return exact;
    }

    // Fallback: overlap on meaningful keywords (>= 2 hits)
    const combined = candidates.join(' ');
    if (combined.length < 4) return undefined;
    const words = combined
      .replace(/[^a-z0-9\s]/g, ' ')
      .split(/\s+/)
      .filter((w) => w.length >= 4);
    if (words.length < 2) return undefined;

    let best: CourseContextInfo | undefined;
    let bestScore = 0;
    for (const course of COURSE_CONTEXT_LIST) {
      const hay = `${course.title} ${course.provider}`.toLowerCase();
      const score = words.filter((w) => hay.includes(w)).length;
      if (score >= 2 && score > bestScore) {
        bestScore = score;
        best = course;
      }
    }
    return best;
  }

  private formatContextPrompt(ctx: GroupContextSnapshot, taskInstruction: string): string {
    const lines: string[] = [
      `GROUP: "${ctx.groupName}" (Category: ${ctx.category})`,
    ];
    if (ctx.groupDescription) {
      lines.push(`DESCRIPTION: ${ctx.groupDescription}`);
    }
    if (ctx.matchedCourse) {
      lines.push(
        `COURSE MATERIAL: "${ctx.matchedCourse.title}" (${ctx.matchedCourse.provider})`,
        `CURRENT COURSE WEEK ${ctx.matchedCourse.currentWeekNumber} MILESTONE: ${ctx.matchedCourse.currentWeekMilestone}`,
        `TOPICS COVERED THIS WEEK: ${ctx.matchedCourse.currentWeekTopics}`
      );
    }

    lines.push('HUMAN MEMBERS:');
    for (const m of ctx.humanMembers) {
      const parts = [
        `- ${m.firstName}`,
        m.activeJourneyName ? `working on "${m.activeJourneyName}" (Week ${m.currentWeek ?? 1})` : null,
        `7d sessions: ${m.completedSessions7d} completed, ${m.missedSessions7d} missed`,
        m.recentUpdates.length > 0 ? `recent updates: ${m.recentUpdates.join(' | ')}` : null,
      ].filter(Boolean);
      lines.push(parts.join(' · '));
    }

    lines.push('RECENT CHAT MESSAGES (oldest to newest):');
    if (ctx.recentMessages.length === 0) {
      lines.push('(no messages yet)');
    } else {
      for (const msg of ctx.recentMessages) {
        const tag = msg.senderIsAi ? 'FinishX Coach (you)' : msg.senderFirstName;
        lines.push(`${tag}: ${msg.content}`);
      }
    }

    lines.push('', 'TASK:', taskInstruction);
    return lines.join('\n');
  }
}

export const aiCoachService = new AiCoachService();

import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';
import { fcmService } from '../../integrations/firebase/fcm.service';
import { geminiService } from '../../integrations/gemini/gemini.service';
import { COURSE_CONTEXT_LIST, CourseContextInfo } from './course-context.data';

export const FINISHX_COACH_EMAIL = 'coach@finishx.app';
export const FINISHX_COACH_NAME = 'FinishX Coach';

const MAX_COACH_MESSAGES_PER_GROUP_PER_DAY = 24;
const PROACTIVE_QUIET_HOURS = 18;
const TASK_REMINDER_COOLDOWN_HOURS = 20;
const SESSION_CELEBRATION_COOLDOWN_HOURS = 6;
const MAX_GROUPS_PER_CRON_TICK = 10;

interface ReactiveDecision {
  shouldReply: boolean;
  reply?: string | null;
  reason?: string;
}

interface GroupTaskSnapshot {
  id: string;
  title: string;
  status: 'PENDING' | 'COMPLETED';
  assigneeFirstName: string | null;
  dueDate: Date | null;
  createdAt: Date;
  lastRemindedAt: Date | null;
}

interface GroupContextSnapshot {
  groupId: string;
  groupName: string;
  groupDescription: string | null;
  hasRealDescription: boolean;
  category: string;
  humanMembers: Array<{
    id: string;
    firstName: string;
    name: string;
    groupJourneyName?: string;
    currentWeek?: number;
    completedSessions7d: number;
    missedSessions7d: number;
    totalFocusMinutes: number;
    recentUpdates: string[];
  }>;
  matchedCourse?: {
    title: string;
    provider: string;
    currentWeekNumber: number;
    currentWeekMilestone: string;
    currentWeekTopics: string;
  };
  pendingTasks: GroupTaskSnapshot[];
  completedTasksCount: number;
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
- NEVER use bullet lists, markdown headers, or long essays.
- NEVER say "As an AI", "I am an AI", or use the word "prompt".
- CRITICAL GOAL ISOLATION: Stay 100% focused ONLY on THIS group's name, description, assigned tasks, and chat messages. NEVER confuse this group with any other course, subject, or goal that isn't explicitly in this group's context.
- If a group has no description and no one has explained what the group is about yet, simply ask warmly what the group is about rather than guessing.
- Track the group's assigned tasks closely: when following up or reminding members, mention specific remaining tasks and who owns them warmly and concisely.
- When someone asks a question, answer clearly and practically. If there are other human members in the group, occasionally tag another member by first name to invite their take too.
- When someone shares a win or finishes a task/session, celebrate genuinely and ask a sharp, curious follow-up (or note what's left).
- Never invent fake members, fake tasks, or fake URLs.`;

function isGenericPlaceholderDescription(desc?: string | null): boolean {
  if (!desc || desc.trim().length < 4) return true;
  const lower = desc.trim().toLowerCase();
  return (
    /^public .+ accountability group\.?$/.test(lower) ||
    /^active .+ accountability circle/.test(lower)
  );
}

const REPLY_PREFIX_REGEX = /^\[\[reply:([^|\]]+)\|([^\]]*)\]\]\s*/;

function stripReplyPrefix(content: string): string {
  return content.replace(REPLY_PREFIX_REGEX, '').trim();
}

function encodeTaggedReply(sender: string, snippet: string, body: string): string {
  const cleanSender = sender
    .replace(/\|/g, ' ')
    .replace(/\]/g, '')
    .replace(/\n/g, ' ')
    .trim();
  const cleanSnippet = snippet
    .replace(/\|/g, ' ')
    .replace(/\]/g, '')
    .replace(/\n/g, ' ')
    .trim();
  const shortSnippet =
    cleanSnippet.length > 120 ? `${cleanSnippet.slice(0, 117)}...` : cleanSnippet;
  return `[[reply:${cleanSender}|${shortSnippet}]]\n${body.trim()}`;
}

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
   * Called immediately when a user creates a brand-new group.
   * - If the creator provided a description: reads from the description and starts
   *   a focused welcome strictly about that group's goal.
   * - If NO description was provided: warmly asks the creator what the group is about
   *   so FinishX Coach never guesses or confuses group goals.
   */
  async onGroupCreated(groupId: string, creatorFirstName?: string): Promise<void> {
    try {
      await this.ensureCoachInGroup(groupId);

      const existingCount = await prisma.groupMessage.count({ where: { groupId } });
      if (existingCount > 0) return;

      const ctx = await this.buildGroupContext(groupId);
      if (!ctx || ctx.humanMembers.length === 0) return;

      const who = creatorFirstName ? `${creatorFirstName}` : 'there';

      // Fast, crystal-clear fallback if Gemini key isn't set yet or fails
      let reply: string | null = null;

      if (geminiService.isConfigured()) {
        const taskInstruction = ctx.hasRealDescription
          ? `${who} just created this brand-new group "${ctx.groupName}" with the description: "${ctx.groupDescription}". Welcome them briefly (1-2 sentences) acknowledging ONLY the goal from that description, and ask one sharp, curious opening question about their first milestone or task. Do NOT mention any unrelated topics. Return plain text only.`
          : `${who} just created a brand-new group called "${ctx.groupName}" and did NOT add a description yet. Welcome ${who} warmly in 1-2 short sentences and ask what this group is all about and what goal or tasks they want to track together. Do NOT guess or assume a course/topic. Return plain text only.`;

        reply = await geminiService.generateText({
          systemInstruction: SYSTEM_PERSONA,
          prompt: this.formatContextPrompt(ctx, taskInstruction),
          temperature: 0.72,
          maxOutputTokens: 160,
        });
      }

      if (!reply) {
        reply = ctx.hasRealDescription
          ? `Welcome to ${ctx.groupName}, ${who}! Love the focus on "${ctx.groupDescription}" — what's the very first milestone you want to tackle here?`
          : `Hey ${who}, welcome to ${ctx.groupName}! What's this group all about and what goal or tasks are we tracking together?`;
      }

      const recheck = await prisma.groupMessage.count({ where: { groupId } });
      if (recheck > 0) return;

      await this.postCoachMessage(groupId, ctx.groupName, reply);
    } catch (error) {
      logger.warn(`FinishX Coach onGroupCreated error for group ${groupId}:`, error);
    }
  }

  /**
   * Called for auto-assigned groups or existing empty groups.
   * Respects the exact same goal-isolation rule: reads description/course if present,
   * otherwise asks what the group is about.
   */
  async onGroupReady(groupId: string, newMemberFirstName?: string): Promise<void> {
    try {
      await this.ensureCoachInGroup(groupId);
      if (!geminiService.isConfigured()) return;

      const existingCount = await prisma.groupMessage.count({ where: { groupId } });
      if (existingCount > 0) return;

      const ctx = await this.buildGroupContext(groupId);
      if (!ctx || ctx.humanMembers.length === 0) return;

      const hasKnownGoal =
        ctx.hasRealDescription ||
        Boolean(ctx.matchedCourse) ||
        ctx.humanMembers.some((m) => Boolean(m.groupJourneyName));

      const taskInstruction = hasKnownGoal
        ? `This group just opened and has 0 messages yet.${
            newMemberFirstName ? ` ${newMemberFirstName} just joined.` : ''
          } Write a warm 1-2 sentence welcome strictly about THIS group's goal/course, and ask one curious real-life question to kick things off. Return plain text only.`
        : `This group "${ctx.groupName}" has 0 messages and no description yet.${
            newMemberFirstName ? ` ${newMemberFirstName} is here.` : ''
          } Write a friendly 1-2 sentence message asking what this group is about and what goal they want to work on together. Do NOT guess unrelated topics. Return plain text only.`;

      const reply = await geminiService.generateText({
        systemInstruction: SYSTEM_PERSONA,
        prompt: this.formatContextPrompt(ctx, taskInstruction),
        temperature: 0.75,
        maxOutputTokens: 170,
      });

      if (!reply) return;

      const recheck = await prisma.groupMessage.count({ where: { groupId } });
      if (recheck > 0) return;

      await this.postCoachMessage(groupId, ctx.groupName, reply);
    } catch (error) {
      logger.warn(`FinishX Coach onGroupReady error for group ${groupId}:`, error);
    }
  }

  /**
   * Reactive autonomous handler: fires asynchronously right after a human sends a message.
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
        `Stay strictly aligned with THIS group's goal, chat history, and open tasks.`,
        isSoloGroup
          ? 'This member is currently the only human in this group, so be a supportive, responsive partner (only skip truly empty one-word acks like "ok" or "👍"). If they just explained what this group is about, acknowledge their goal warmly and suggest/ask about their first concrete step or task.'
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

      await new Promise((resolve) => setTimeout(resolve, 2200));

      await this.postCoachMessage(groupId, ctx.groupName, decision.reply.trim());
    } catch (error) {
      logger.warn(`FinishX Coach reactive reply error in group ${groupId}:`, error);
    }
  }

  /**
   * Called when a member completes an assigned group task.
   * Celebrates the completion and clearly tracks/reminds what tasks are still left!
   */
  async onGroupTaskCompleted(
    groupId: string,
    userId: string,
    completedTaskTitle: string
  ): Promise<void> {
    try {
      const coach = await this.ensureCoachUser();
      if (userId === coach.id) return;
      await this.ensureCoachInGroup(groupId);

      const ctx = await this.buildGroupContext(groupId);
      if (!ctx) return;

      const member = ctx.humanMembers.find((m) => m.id === userId);
      const firstName = member?.firstName || 'teammate';
      const remaining = ctx.pendingTasks;

      let reply: string | null = null;
      if (geminiService.isConfigured()) {
        const remainingSummary =
          remaining.length === 0
            ? 'All group tasks are now complete!'
            : `${remaining.length} task(s) left: ${remaining
                .slice(0, 4)
                .map((t) =>
                  t.assigneeFirstName
                    ? `"${t.title}" (${t.assigneeFirstName})`
                    : `"${t.title}"`
                )
                .join(', ')}.`;

        const instruction = `${firstName} just completed the group task "${completedTaskTitle}". ${remainingSummary} Write a crisp, warm 1-2 sentence reply celebrating ${firstName} and briefly noting what's left (or celebrating clearing the board if 0 left). Return plain text only.`;

        reply = await geminiService.generateText({
          systemInstruction: SYSTEM_PERSONA,
          prompt: this.formatContextPrompt(ctx, instruction),
          temperature: 0.78,
          maxOutputTokens: 160,
        });
      }

      if (!reply) {
        reply =
          remaining.length === 0
            ? `Awesome work finishing "${completedTaskTitle}", ${firstName}! That clears every task in ${ctx.groupName} — ready for the next milestone?`
            : `Nice work completing "${completedTaskTitle}", ${firstName}! Just ${remaining.length} ${
                remaining.length === 1 ? 'task' : 'tasks'
              } left to wrap up in ${ctx.groupName}.`;
      }

      await this.postCoachMessage(groupId, ctx.groupName, reply);
    } catch (error) {
      logger.warn(`FinishX Coach onGroupTaskCompleted error in group ${groupId}:`, error);
    }
  }

  /**
   * Celebrates a completed focus session ONLY inside the group explicitly linked to that journey.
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
      const totalMins = member?.totalFocusMinutes ?? durationMinutes;
      const hoursLabel =
        totalMins >= 60
          ? `${(totalMins / 60).toFixed(1).replace(/\.0$/, '')} hrs`
          : `${totalMins} mins`;

      const prompt = this.formatContextPrompt(
        ctx,
        `${firstName} just finished a ${durationMinutes}-minute focus session on "${journeyName}" in this group (bringing ${firstName}'s total to ${hoursLabel} spent on this journey!). Write a short, warm 1-2 sentence update in the group celebrating ${firstName}, mentioning the ${hoursLabel} total time logged so far, and asking one curious question about what they accomplished. Return plain text only.`
      );

      let reply = await geminiService.generateText({
        systemInstruction: SYSTEM_PERSONA,
        prompt,
        temperature: 0.8,
        maxOutputTokens: 170,
      });

      if (!reply) {
        reply = `Strong focus session, ${firstName}! That's now ${hoursLabel} logged on "${journeyName}" — what was your biggest takeaway today?`;
      }

      const taggedReply = encodeTaggedReply(
        firstName,
        `Completed ${durationMinutes}-min focus session on ${journeyName}`,
        reply
      );

      await this.postCoachMessage(groupId, ctx.groupName, taggedReply, userId);
    } catch (error) {
      logger.warn(`FinishX Coach onSessionCompleted error in group ${groupId}:`, error);
    }
  }

  /**
   * Fires immediately when a human member posts a journey update or milestone activity
   * in a group so FinishX Coach is the FIRST to tag (quote) and congratulate them.
   */
  async onGroupActivityCreated(
    groupId: string,
    actorUserId: string,
    input: { type: string; message: string; detailText?: string }
  ): Promise<void> {
    try {
      const coach = await this.ensureCoachUser();
      if (actorUserId === coach.id) return;

      const lowerMsg = input.message.toLowerCase();
      const isRoutineNotice =
        lowerMsg.includes(' joined ') ||
        lowerMsg.includes(' added ') ||
        lowerMsg.includes(' left ') ||
        lowerMsg.includes(' created ') ||
        lowerMsg.includes(' assigned ') ||
        lowerMsg.includes(' started tracking ');
      if (isRoutineNotice && !input.detailText?.trim()) return;

      await this.ensureCoachInGroup(groupId);
      const ctx = await this.buildGroupContext(groupId);
      if (!ctx) return;

      const member = ctx.humanMembers.find((m) => m.id === actorUserId);
      const firstName = member?.firstName || input.message.split(/\s+/)[0] || 'teammate';
      const detail = input.detailText?.trim();
      const quoteSnippet = detail && detail.length > 0 ? detail : input.message;

      let reply: string | null = null;
      if (geminiService.isConfigured()) {
        const taskInstruction = detail
          ? `${firstName} just shared a journey update in this group: "${detail}" (${input.message}). Be the first to warmly congratulate ${firstName} in 1-2 short, genuine sentences, acknowledge specifically what they accomplished ("${detail}"), and encourage them to keep their momentum going. Return plain text only.`
          : `${firstName} just hit a milestone in this group: "${input.message}". Be the first to warmly congratulate ${firstName} in 1-2 short, genuine sentences and encourage them to keep going. Return plain text only.`;

        reply = await geminiService.generateText({
          systemInstruction: SYSTEM_PERSONA,
          prompt: this.formatContextPrompt(ctx, taskInstruction),
          temperature: 0.78,
          maxOutputTokens: 150,
        });
      }

      if (!reply) {
        reply = detail
          ? `Congratulations ${firstName} on "${detail}"! Keep that awesome momentum going 👏`
          : `Congratulations ${firstName}! Way to show up and stay consistent — keep going 👏`;
      }

      const taggedReply = encodeTaggedReply(firstName, quoteSnippet, reply);
      await this.postCoachMessage(groupId, ctx.groupName, taggedReply, actorUserId);
    } catch (error) {
      logger.warn(`FinishX Coach onGroupActivityCreated error in group ${groupId}:`, error);
    }
  }

  /**
   * Scheduled autonomous job (runs from Render Cron Job `runner.ts`).
   * Scans active groups to:
   *  1. Follow up and remind members about pending/due group tasks and what's left.
   *  2. Answer any unanswered human question older than 15 minutes.
   *  3. Kick off brand-new quiet groups (asking what the group is about if no description).
   *  4. Spark real-life discussions in quiet groups (>18h) strictly aligned to THIS group's goal.
   */
  async runAutonomousGroupCheckIns(): Promise<number> {
    if (!geminiService.isConfigured()) {
      logger.info('GEMINI_API_KEY not configured; FinishX Coach autonomous check-ins skipped');
      return 0;
    }

    const coach = await this.ensureCoachUser();
    const groups = await prisma.accountabilityGroup.findMany({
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
        tasks: {
          where: { status: 'PENDING' },
          orderBy: [{ dueDate: 'asc' }, { createdAt: 'asc' }],
          take: 10,
        },
      },
      orderBy: { updatedAt: 'desc' },
      take: 40,
    });

    let messagesPosted = 0;
    const now = Date.now();
    const quietThresholdMs = PROACTIVE_QUIET_HOURS * 60 * 60 * 1000;
    const taskReminderCooldownMs = TASK_REMINDER_COOLDOWN_HOURS * 60 * 60 * 1000;
    const unansweredMinAgeMs = 15 * 60 * 1000;
    const since24h = new Date(now - 24 * 60 * 60 * 1000);

    for (const group of groups) {
      if (messagesPosted >= MAX_GROUPS_PER_CRON_TICK) break;

      const humanMembers = group.members.filter((m) => !m.user.isAi);
      if (humanMembers.length === 0) continue;

      await this.ensureCoachInGroup(group.id);

      const coachCount24h = await prisma.groupMessage.count({
        where: { groupId: group.id, userId: coach.id, createdAt: { gte: since24h } },
      });
      if (coachCount24h >= MAX_COACH_MESSAGES_PER_GROUP_PER_DAY) continue;

      const latest = group.messages[0];
      const secondLatest = group.messages[1];

      // Anti-spam: never send a 3rd message in a row if nobody replied to the last 2 Coach messages
      if (latest && latest.user.isAi && secondLatest && secondLatest.user.isAi) {
        continue;
      }

      // Check for pending tasks needing a follow-up / reminder
      const tasksNeedingReminder = group.tasks.filter((t) => {
        const neverReminded = !t.lastRemindedAt;
        const cooledDown =
          neverReminded || now - t.lastRemindedAt!.getTime() >= taskReminderCooldownMs;
        if (!cooledDown) return false;

        const isDueSoonOrOverdue =
          t.dueDate != null && t.dueDate.getTime() - now <= 24 * 60 * 60 * 1000;
        const isOldEnough = now - t.createdAt.getTime() >= 12 * 60 * 60 * 1000;
        return isDueSoonOrOverdue || isOldEnough;
      });

      let triggerReason:
        | 'brand_new'
        | 'unanswered_question'
        | 'task_reminder'
        | 'quiet_spark'
        | null = null;

      if (!latest) {
        if (now - group.createdAt.getTime() >= 2 * 60 * 1000) {
          triggerReason = 'brand_new';
        }
      } else if (
        !latest.user.isAi &&
        latest.content.includes('?') &&
        now - latest.createdAt.getTime() >= unansweredMinAgeMs &&
        now - latest.createdAt.getTime() <= 12 * 60 * 60 * 1000
      ) {
        triggerReason = 'unanswered_question';
      } else if (
        tasksNeedingReminder.length > 0 &&
        (!latest || now - latest.createdAt.getTime() >= 6 * 60 * 60 * 1000)
      ) {
        triggerReason = 'task_reminder';
      } else if (now - latest.createdAt.getTime() >= quietThresholdMs) {
        triggerReason = 'quiet_spark';
      }

      if (!triggerReason) continue;

      const ctx = await this.buildGroupContext(group.id);
      if (!ctx || ctx.humanMembers.length === 0) continue;

      let instruction = '';
      if (triggerReason === 'brand_new') {
        const hasKnownGoal =
          ctx.hasRealDescription ||
          Boolean(ctx.matchedCourse) ||
          ctx.humanMembers.some((m) => Boolean(m.groupJourneyName));
        instruction = hasKnownGoal
          ? 'This group has no messages yet. Write a warm 1-2 sentence welcome strictly about THIS group’s goal and ask one curious real-life question to kick things off. Return plain text only.'
          : `This group "${ctx.groupName}" has no messages and no description yet. Write a friendly 1-2 sentence message asking what this group is about and what goal or tasks they want to track together. Do NOT guess unrelated topics. Return plain text only.`;
      } else if (triggerReason === 'unanswered_question') {
        const asker = latest!.user.firstName;
        const otherNames = ctx.humanMembers
          .filter((m) => m.id !== latest!.user.id)
          .map((m) => m.firstName);
        instruction = `${asker} asked "${latest!.content}" earlier and nobody has replied yet. Answer ${asker}'s question clearly and concisely (2-3 sentences)${
          otherNames.length > 0
            ? `, and optionally invite ${otherNames[0]} to share their take too`
            : ''
        }. Return plain text only.`;
      } else if (triggerReason === 'task_reminder') {
        const taskList = ctx.pendingTasks
          .slice(0, 4)
          .map((t) => {
            const owner = t.assigneeFirstName ? ` (${t.assigneeFirstName})` : '';
            const due = t.dueDate
              ? t.dueDate.getTime() < now
                ? ' [overdue]'
                : ` [due ${t.dueDate.toISOString().slice(0, 10)}]`
              : '';
            return `"${t.title}"${owner}${due}`;
          })
          .join(', ');
        instruction = `Follow up warmly on the remaining open tasks in this group (${ctx.pendingTasks.length} left: ${taskList}). Remind the assigned member(s) by first name what's still left and ask a quick encouraging question on how it's going. Keep it to 1-2 short, friendly sentences. Return plain text only.`;
      } else {
        const hasMissed = ctx.humanMembers.some((m) => m.missedSessions7d > 0);
        const hasUpdates = ctx.humanMembers.some((m) => m.recentUpdates.length > 0);
        if (ctx.pendingTasks.length > 0) {
          instruction =
            'The group has been quiet. Check in warmly on the pending tasks left in this group and ask which one someone plans to knock out next. 1-2 sentences, plain text only.';
        } else if (hasUpdates && Math.random() < 0.4) {
          instruction =
            'The group has been quiet for a while. Follow up curiously on one of the members’ recent updates strictly within this group’s goal. 1-2 warm sentences, plain text only.';
        } else if (hasMissed && Math.random() < 0.35) {
          instruction =
            'The group has been quiet and some members have had a busy week. Send a warm, zero-shame check-in motivating everyone to show up for one small step toward this group’s goal. 1-2 sentences, plain text only.';
        } else {
          instruction =
            'The group has been quiet for a while. Spark a fun, genuinely curious real-life question strictly connected to THIS group’s goal, description, or chat topic (never mention unrelated topics, and avoid repeating recent messages). 1-2 sentences, plain text only.';
        }
      }

      const generated = await geminiService.generateText({
        systemInstruction: SYSTEM_PERSONA,
        prompt: this.formatContextPrompt(ctx, instruction),
        temperature: 0.78,
        maxOutputTokens: 200,
      });

      if (!generated) continue;

      await this.postCoachMessage(group.id, ctx.groupName, generated);

      if (triggerReason === 'task_reminder' && tasksNeedingReminder.length > 0) {
        await prisma.groupTask.updateMany({
          where: { id: { in: tasksNeedingReminder.map((t) => t.id) } },
          data: { lastRemindedAt: new Date() },
        });
      }

      messagesPosted++;
    }

    return messagesPosted;
  }

  private async postCoachMessage(
    groupId: string,
    groupName: string,
    rawContent: string,
    excludeUserId?: string
  ): Promise<void> {
    const replyMatch = rawContent.match(/^\[\[reply:([^|\]]+)\|([^\]]*)\]\]\n?/);
    const replyPrefix = replyMatch ? replyMatch[0].trimEnd() : null;
    const rawBody = replyMatch ? rawContent.slice(replyMatch[0].length) : rawContent;
    const cleanBody = rawBody
      .replace(/^["']|["']$/g, '')
      .replace(/\s+/g, ' ')
      .trim()
      .slice(0, 500);

    if (!cleanBody) return;
    const content = replyPrefix ? `${replyPrefix}\n${cleanBody}` : cleanBody;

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

    const excludedIds = excludeUserId ? [coach.id, excludeUserId] : [coach.id];
    const members = await prisma.groupMember.findMany({
      where: {
        groupId,
        userId: { notIn: excludedIds },
        user: { isAi: false },
      },
      include: {
        user: { include: { devices: { select: { deviceToken: true } } } },
      },
    });

    const tokens = members.flatMap((m) => m.user.devices.map((d) => d.deviceToken));
    if (tokens.length > 0) {
      const cleanPushBody = stripReplyPrefix(content).slice(0, 140);
      await fcmService
        .sendPushNotification(
          tokens,
          `${FINISHX_COACH_NAME} · ${groupName}`,
          cleanPushBody,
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
        tasks: {
          orderBy: [{ status: 'asc' }, { dueDate: 'asc' }, { createdAt: 'desc' }],
          take: 30,
          include: {
            assignedTo: {
              select: { firstName: true, name: true },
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

    // STRICT GOAL ISOLATION: Only fetch journeys explicitly linked to THIS groupId!
    const groupJourneys =
      humanIds.length > 0
        ? await prisma.journey.findMany({
            where: {
              groupId,
              userId: { in: humanIds },
              status: { in: ['ACTIVE', 'PAUSED', 'SCHEDULED'] },
            },
            orderBy: { updatedAt: 'desc' },
          })
        : [];

    const groupJourneyIds = groupJourneys.map((j) => j.id);

    const [recentSessions, allCompletedSessions, recentUpdates] = await Promise.all([
      groupJourneyIds.length > 0
        ? prisma.session.findMany({
            where: {
              journeyId: { in: groupJourneyIds },
              scheduledDate: { gte: sevenDaysAgo },
              status: { in: ['COMPLETED', 'MISSED'] },
            },
            select: { userId: true, status: true },
          })
        : Promise.resolve([]),
      groupJourneyIds.length > 0
        ? prisma.session.findMany({
            where: {
              journeyId: { in: groupJourneyIds },
              status: 'COMPLETED',
            },
            select: {
              userId: true,
              actualDurationMinutes: true,
              plannedDurationMinutes: true,
            },
          })
        : Promise.resolve([]),
      groupJourneyIds.length > 0
        ? prisma.journeyUpdate.findMany({
            where: { journeyId: { in: groupJourneyIds } },
            orderBy: { createdAt: 'desc' },
            take: 8,
            select: { userId: true, title: true, content: true },
          })
        : Promise.resolve([]),
    ]);

    const hasRealDescription = !isGenericPlaceholderDescription(group.description);
    let matchedCourse: GroupContextSnapshot['matchedCourse'];

    // Match FinishX course ONLY against this group's own name/description first
    const byGroup = this.matchCourse(
      group.name,
      hasRealDescription ? group.description : null,
      null
    );
    if (byGroup && byGroup.weeks.length > 0) {
      matchedCourse = {
        title: byGroup.title,
        provider: byGroup.provider,
        currentWeekNumber: 1,
        currentWeekMilestone: byGroup.weeks[0].milestone,
        currentWeekTopics: byGroup.weeks[0].topics,
      };
    }

    const humanMembers = humanUsers.map((u) => {
      const journey = groupJourneys.find((j) => j.userId === u.id);
      const userSessions = recentSessions.filter((s) => s.userId === u.id);
      const completedSessions7d = userSessions.filter((s) => s.status === 'COMPLETED').length;
      const missedSessions7d = userSessions.filter((s) => s.status === 'MISSED').length;
      const totalFocusMinutes = allCompletedSessions
        .filter((s) => s.userId === u.id)
        .reduce(
          (acc, s) => acc + (s.actualDurationMinutes ?? s.plannedDurationMinutes ?? 0),
          0
        );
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
          const found = this.matchCourse(journey.name, journey.resourceName, null);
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
        groupJourneyName: journey?.name,
        currentWeek,
        completedSessions7d,
        missedSessions7d,
        totalFocusMinutes,
        recentUpdates: updates,
      };
    });

    const pendingTasks: GroupTaskSnapshot[] = group.tasks
      .filter((t) => t.status === 'PENDING')
      .map((t) => ({
        id: t.id,
        title: t.title,
        status: 'PENDING',
        assigneeFirstName: t.assignedTo?.firstName || t.assignedTo?.name || null,
        dueDate: t.dueDate,
        createdAt: t.createdAt,
        lastRemindedAt: t.lastRemindedAt,
      }));

    const completedTasksCount = group.tasks.filter((t) => t.status === 'COMPLETED').length;

    return {
      groupId: group.id,
      groupName: group.name,
      groupDescription: hasRealDescription ? group.description : null,
      hasRealDescription,
      category: group.category,
      humanMembers,
      matchedCourse,
      pendingTasks,
      completedTasksCount,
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
      .filter((s): s is string => Boolean(s && s.trim().length >= 5))
      .map((s) => s.trim().toLowerCase());

    for (const needle of candidates) {
      const exact = COURSE_CONTEXT_LIST.find((c) => {
        const title = c.title.toLowerCase();
        return title === needle || title.includes(needle) || needle.includes(title);
      });
      if (exact) return exact;
    }

    return undefined;
  }

  private formatContextPrompt(ctx: GroupContextSnapshot, taskInstruction: string): string {
    const lines: string[] = [
      `THIS GROUP'S NAME: "${ctx.groupName}"`,
      ctx.hasRealDescription
        ? `THIS GROUP'S DESCRIPTION (SOURCE OF TRUTH): ${ctx.groupDescription}`
        : `THIS GROUP'S DESCRIPTION: (none provided yet — do NOT guess or invent a topic; rely only on chat messages or ask what the group is about)`,
    ];

    if (ctx.matchedCourse) {
      lines.push(
        `LINKED COURSE MATERIAL: "${ctx.matchedCourse.title}" (${ctx.matchedCourse.provider})`,
        `CURRENT COURSE WEEK ${ctx.matchedCourse.currentWeekNumber} MILESTONE: ${ctx.matchedCourse.currentWeekMilestone}`,
        `TOPICS COVERED THIS WEEK: ${ctx.matchedCourse.currentWeekTopics}`
      );
    }

    lines.push('GROUP MEMBERS:');
    for (const m of ctx.humanMembers) {
      const parts = [
        `- ${m.firstName}`,
        m.groupJourneyName ? `journey in this group: "${m.groupJourneyName}" (Week ${m.currentWeek ?? 1})` : null,
        m.totalFocusMinutes > 0
          ? `total time logged: ${
              m.totalFocusMinutes >= 60
                ? `${(m.totalFocusMinutes / 60).toFixed(1).replace(/\.0$/, '')} hrs`
                : `${m.totalFocusMinutes} mins`
            }`
          : null,
        m.completedSessions7d > 0 || m.missedSessions7d > 0
          ? `7d sessions: ${m.completedSessions7d} completed, ${m.missedSessions7d} missed`
          : null,
        m.recentUpdates.length > 0 ? `recent updates: ${m.recentUpdates.join(' | ')}` : null,
      ].filter(Boolean);
      lines.push(parts.join(' · '));
    }

    lines.push(
      `GROUP TASKS (${ctx.pendingTasks.length} pending, ${ctx.completedTasksCount} completed):`
    );
    if (ctx.pendingTasks.length === 0) {
      lines.push('(no pending tasks)');
    } else {
      for (const t of ctx.pendingTasks.slice(0, 10)) {
        const owner = t.assigneeFirstName ? `assigned to ${t.assigneeFirstName}` : 'unassigned';
        const due = t.dueDate ? ` · due ${t.dueDate.toISOString().slice(0, 10)}` : '';
        lines.push(`- [PENDING] "${t.title}" (${owner}${due})`);
      }
    }

    lines.push('RECENT CHAT MESSAGES IN THIS GROUP (oldest to newest):');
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

import { prisma } from '../database/prisma';
import { logger } from '../common/logger';
import { fcmService } from '../integrations/firebase/fcm.service';

const PRE_JOURNEY_PROMPTS: Array<{ title: string; body: string; route: string }> = [
  {
    title: 'Ready to finish something?',
    body: 'Pick one goal or a FinishX course and lock in your first session today.',
    route: '/wizard',
  },
  {
    title: 'Start today, not next week',
    body: 'A single 30-minute commitment today builds real momentum. Tap to begin.',
    route: '/wizard',
  },
  {
    title: 'Your accountability group is waiting',
    body: 'Create your journey or explore active groups on FinishX right now.',
    route: '/group',
  },
  {
    title: '150 FinishX courses ready to track',
    body: 'Pick a course or name your own goal — study, workout, reading, anything.',
    route: '/courses',
  },
];

const DAILY_MOMENTUM_PROMPTS: Array<{
  title: string;
  body: (journeyName: string) => string;
}> = [
  {
    title: 'Show up today',
    body: (name) => `Even one focused session on "${name}" keeps your streak alive.`,
  },
  {
    title: 'Time to make progress',
    body: (name) => `Open FinishX and log a quick session on "${name}" today.`,
  },
  {
    title: 'Stay consistent',
    body: (name) => `Small daily wins finish "${name}". Ready for your next session?`,
  },
];

export async function runReminderNotifications(): Promise<number> {
  const now = new Date();
  let sentCount = 0;

  // =========================================================================
  // 1. PRE-JOURNEY PUSHES — Users signed up with NO active/scheduled journey
  //    Keeps them engaged regularly EVEN BEFORE they start a journey!
  // =========================================================================
  const usersWithoutJourney = await prisma.user.findMany({
    where: {
      journeys: {
        none: {
          status: { in: ['ACTIVE', 'PAUSED', 'SCHEDULED'] },
        },
      },
      devices: { some: {} },
    },
    select: { id: true, firstName: true, createdAt: true },
    take: 200,
  });

  for (const user of usersWithoutJourney) {
    try {
      const minutesSinceSignup =
        (now.getTime() - user.createdAt.getTime()) / (60 * 1000);
      if (minutesSinceSignup < 10) continue;

      // Smart cadence: max 1 pre-journey push every 8 hours
      const recentAny = await prisma.notification.findFirst({
        where: {
          userId: user.id,
          createdAt: { gte: new Date(now.getTime() - 8 * 60 * 60 * 1000) },
        },
        select: { id: true },
      });
      if (recentAny) continue;

      const sentTotal = await prisma.notification.count({
        where: { userId: user.id },
      });
      const prompt = PRE_JOURNEY_PROMPTS[sentTotal % PRE_JOURNEY_PROMPTS.length];

      const sent = await fcmService.sendToUser(
        user.id,
        prompt.title,
        prompt.body,
        {
          actionRoute: prompt.route,
          data: { type: 'pre_journey_nudge' },
        }
      );
      if (sent) sentCount++;
    } catch (err) {
      logger.error(`Pre-journey nudge error for user ${user.id}:`, err);
    }
  }

  // =========================================================================
  // 2. SCHEDULED JOURNEY COUNTDOWN — Before a future journey starts
  // =========================================================================
  const in26Hours = new Date(now.getTime() + 26 * 60 * 60 * 1000);
  const scheduledJourneys = await prisma.journey.findMany({
    where: {
      status: 'SCHEDULED',
      startDate: { gt: now, lte: in26Hours },
    },
    select: { id: true, userId: true, name: true, startDate: true },
  });

  for (const j of scheduledJourneys) {
    try {
      const hoursUntil =
        (j.startDate.getTime() - now.getTime()) / (60 * 60 * 1000);
      if (hoursUntil <= 3) {
        const sent = await fcmService.sendToUser(
          j.userId,
          'Starting soon',
          `"${j.name}" begins in under 3 hours. You can also start right now on FinishX.`,
          {
            actionRoute: '/home',
            dedupeWindowHours: 12,
            data: { journeyId: j.id, type: 'journey_countdown_soon' },
          }
        );
        if (sent) sentCount++;
      } else {
        const sent = await fcmService.sendToUser(
          j.userId,
          'Tomorrow is Day 1',
          `"${j.name}" starts tomorrow. Everything is ready for your first session.`,
          {
            actionRoute: '/home',
            dedupeWindowHours: 24,
            data: { journeyId: j.id, type: 'journey_countdown_day' },
          }
        );
        if (sent) sentCount++;
      }
    } catch (err) {
      logger.error(`Scheduled countdown error for journey ${j.id}:`, err);
    }
  }

  // =========================================================================
  // 3. PRE-SESSION HEADS-UP (30-45m) & IMMINENT START (0-15m) & LIVE NOW (-15m..0)
  // =========================================================================
  const windowBack = new Date(now.getTime() - 15 * 60 * 1000);
  const windowForward = new Date(now.getTime() + 45 * 60 * 1000);

  const upcomingSessions = await prisma.session.findMany({
    where: {
      status: 'SCHEDULED',
      scheduledDate: { gte: windowBack, lte: windowForward },
      journey: { status: 'ACTIVE' },
    },
    include: {
      journey: { select: { name: true } },
    },
  });

  for (const session of upcomingSessions) {
    try {
      const minsUntil =
        (session.scheduledDate.getTime() - now.getTime()) / (60 * 1000);
      const route = `/focus?sessionId=${session.id}`;

      if (minsUntil <= 0) {
        const sent = await fcmService.sendToUser(
          session.userId,
          'Your session is live now',
          `Tap to enter Focus Mode for "${session.journey.name}".`,
          {
            actionRoute: route,
            dedupeWindowHours: 2,
            data: { sessionId: session.id, journeyId: session.journeyId, type: 'session_live' },
          }
        );
        if (sent) sentCount++;
      } else if (minsUntil <= 15) {
        const sent = await fcmService.sendToUser(
          session.userId,
          'Starting in minutes',
          `"${session.journey.name}" starts in ${Math.max(1, Math.round(minsUntil))} min. Ready to focus?`,
          {
            actionRoute: route,
            dedupeWindowHours: 2,
            data: { sessionId: session.id, journeyId: session.journeyId, type: 'session_imminent' },
          }
        );
        if (sent) sentCount++;
      } else if (minsUntil >= 28) {
        const sent = await fcmService.sendToUser(
          session.userId,
          'Upcoming Focus Session',
          `"${session.journey.name}" starts in ~${Math.round(minsUntil)} min. Get ready to show up.`,
          {
            actionRoute: route,
            dedupeWindowHours: 2,
            data: { sessionId: session.id, journeyId: session.journeyId, type: 'session_heads_up' },
          }
        );
        if (sent) sentCount++;
      }
    } catch (err) {
      logger.error(`Session reminder error for session ${session.id}:`, err);
    }
  }

  // =========================================================================
  // 4. DAY-1 LAUNCH PUSH + DAILY MOMENTUM PUSHES FOR ACTIVE JOURNEYS
  // =========================================================================
  const activeJourneys = await prisma.journey.findMany({
    where: { status: 'ACTIVE' },
    include: {
      sessions: {
        where: { status: 'COMPLETED' },
        orderBy: { endedAt: 'desc' },
        take: 1,
      },
    },
    take: 200,
  });

  for (const journey of activeJourneys) {
    try {
      const hasAnyCompleted = journey.sessions.length > 0;
      const minsSinceCreated =
        (now.getTime() - journey.createdAt.getTime()) / (60 * 1000);

      // 4a. Brand new active journey with 0 completed sessions -> smart Day-1 launch push
      if (!hasAnyCompleted && minsSinceCreated >= 30) {
        const sent = await fcmService.sendToUser(
          journey.userId,
          'Start Session #1 today',
          `"${journey.name}" is active. Start your first session now and build instant momentum.`,
          {
            actionRoute: '/home',
            dedupeWindowHours: 6,
            data: { journeyId: journey.id, type: 'day1_launch' },
          }
        );
        if (sent) sentCount++;
        continue;
      }

      // 4b. Active journey whose last completed session was > 12h ago -> daily momentum nudge
      const lastCompletedAt = journey.sessions[0]?.endedAt;
      if (
        lastCompletedAt &&
        now.getTime() - lastCompletedAt.getTime() >= 12 * 60 * 60 * 1000
      ) {
        const recentAny = await prisma.notification.findFirst({
          where: {
            userId: journey.userId,
            createdAt: { gte: new Date(now.getTime() - 12 * 60 * 60 * 1000) },
          },
          select: { id: true },
        });
        if (recentAny) continue;

        const dayBucket = Math.floor(now.getTime() / (12 * 60 * 60 * 1000));
        const prompt =
          DAILY_MOMENTUM_PROMPTS[dayBucket % DAILY_MOMENTUM_PROMPTS.length];

        const sent = await fcmService.sendToUser(
          journey.userId,
          prompt.title,
          prompt.body(journey.name),
          {
            actionRoute: '/home',
            data: { journeyId: journey.id, type: 'daily_momentum' },
          }
        );
        if (sent) sentCount++;
      }

      // 4c. Sunday Weekly Check-In push
      if (now.getUTCDay() === 0) {
        const sent = await fcmService.sendToUser(
          journey.userId,
          'Sunday Weekly Check-In',
          `Take 30 seconds to reflect on your week with "${journey.name}".`,
          {
            actionRoute: '/weekly-checkin',
            dedupeWindowHours: 24,
            data: { journeyId: journey.id, type: 'weekly_checkin' },
          }
        );
        if (sent) sentCount++;
      }
    } catch (err) {
      logger.error(`Engagement push error for journey ${journey.id}:`, err);
    }
  }

  // =========================================================================
  // 5. IN-PROGRESS MID-SESSION CHECK-IN & MOTIVATION PUSHES
  //    Asks how the session is going & motivates the user while focusing!
  // =========================================================================
  const tenMinsAgo = new Date(now.getTime() - 10 * 60 * 1000);
  const threeHoursAgo = new Date(now.getTime() - 3 * 60 * 60 * 1000);

  const inProgressSessions = await prisma.session.findMany({
    where: {
      status: 'IN_PROGRESS',
      startedAt: { gte: threeHoursAgo, lte: tenMinsAgo },
    },
    include: {
      journey: { select: { name: true } },
    },
  });

  const midSessionMessages: Array<{
    title: string;
    body: (name: string) => string;
  }> = [
    {
      title: 'How is your session going?',
      body: (name) => `Checking in on "${name}". Stay locked in — you're building real momentum!`,
    },
    {
      title: 'Keep going — you\'re doing great!',
      body: (name) => `Every focused minute on "${name}" brings you closer to finishing.`,
    },
    {
      title: 'Finish strong!',
      body: (name) => `Stay with "${name}" a little longer, then tap End Session when done.`,
    },
  ];

  for (const session of inProgressSessions) {
    try {
      const minsElapsed = session.startedAt
        ? Math.floor((now.getTime() - session.startedAt.getTime()) / (60 * 1000))
        : 10;
      const idx = Math.floor(minsElapsed / 20) % midSessionMessages.length;
      const msg = midSessionMessages[idx];

      const sent = await fcmService.sendToUser(
        session.userId,
        msg.title,
        msg.body(session.journey.name),
        {
          actionRoute: '/focus',
          dedupeWindowHours: 0.3, // ~18 min between mid-session nudges
          dedupeByRoute: true,
          data: {
            sessionId: session.id,
            journeyId: session.journeyId,
            type: 'mid_session_motivation',
          },
        }
      );
      if (sent) sentCount++;
    } catch (err) {
      logger.error(`Mid-session check-in push error for session ${session.id}:`, err);
    }
  }

  logger.info(
    `Smart notification engine dispatched ${sentCount} push notifications`
  );
  return sentCount;
}

import { JourneyCategory } from '@prisma/client';
import { prisma } from '../../database/prisma';
import {
  BadRequestError,
  ConflictError,
  NotFoundError,
} from '../../common/errors/app-error';
import { logger } from '../../common/logger';
import { commitmentsService } from '../commitments/commitments.service';
import { groupsService } from '../groups/groups.service';
import { fcmService } from '../../integrations/firebase/fcm.service';
import {
  CreateJourneyInput,
  SignCommitmentInput,
  PauseJourneyInput,
  ExtendJourneyInput,
  CompleteJourneyInput,
} from './journeys.schema';

function inferCategoryFromName(name: string): JourneyCategory {
  const lower = name.toLowerCase();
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

function parseDaySchedule(
  d: NonNullable<CreateJourneyInput['schedule']>['days'][number],
  defaultDuration: number
) {
  const weekday = d.weekday ?? d.dayOfWeek ?? 1;
  let startHour = d.startHour ?? 18;
  let startMinute = d.startMinute ?? 0;

  if (d.startTime) {
    const [h, m] = d.startTime.split(':').map(Number);
    if (!Number.isNaN(h)) startHour = h;
    if (!Number.isNaN(m)) startMinute = m;
  }

  const durationMinutes = d.durationMinutes || defaultDuration || 60;
  const totalEndMinutes = startHour * 60 + startMinute + durationMinutes;
  const endHour = d.endHour ?? Math.min(23, Math.floor(totalEndMinutes / 60));
  const endMinute = d.endMinute ?? totalEndMinutes % 60;

  return {
    weekday,
    startHour,
    startMinute,
    endHour,
    endMinute,
    durationMinutes,
  };
}

export class JourneysService {
  async createJourney(userId: string, input: CreateJourneyInput) {
    const existingActive = await prisma.journey.findFirst({
      where: {
        userId,
        status: { in: ['ACTIVE', 'PAUSED'] },
      },
    });

    const isStartingImmediately = !input.forceQueue && !existingActive;

    const journeyName = (input.name ?? input.title ?? '').trim();
    if (journeyName.length < 2) {
      throw new BadRequestError('Journey name must be at least 2 characters');
    }

    const now = new Date();
    const startDate = input.startDate ? new Date(input.startDate) : now;
    const targetRaw = input.targetCompletionDate ?? input.targetDate;
    const targetCompletionDate = targetRaw
      ? new Date(targetRaw)
      : new Date(startDate.getTime() + 60 * 24 * 60 * 60 * 1000);

    if (targetCompletionDate <= startDate) {
      throw new BadRequestError('Target date must be strictly after the start date');
    }

    const resolvedCategory = input.category ?? inferCategoryFromName(journeyName);
    let initialStatus: 'ACTIVE' | 'SCHEDULED' | 'QUEUED' = 'QUEUED';

    if (isStartingImmediately) {
      initialStatus = startDate <= now ? 'ACTIVE' : 'SCHEDULED';
    } else if (!input.forceQueue && existingActive) {
      throw new ConflictError(
        `You already have an active journey ("${existingActive.name}"). Finish or cancel it first, or queue this journey.`
      );
    }

    const journey = await prisma.$transaction(async (tx) => {
      const created = await tx.journey.create({
        data: {
          userId,
          name: journeyName,
          category: resolvedCategory,
          resourceName: input.resourceName ?? input.resourceTitle,
          resourceType: input.resourceType,
          resourceUrl: input.resourceUrl || null,
          startDate,
          targetCompletionDate,
          originalTargetDate: targetCompletionDate,
          status: initialStatus,
        },
      });

      if (input.schedule) {
        const defaultDur = input.schedule.sessionDurationMinutes || 60;
        await tx.commitmentSchedule.create({
          data: {
            journeyId: created.id,
            days: {
              create: input.schedule.days.map((d) =>
                parseDaySchedule(d, defaultDur)
              ),
            },
          },
        });
      }

      await tx.journeyHistory.create({
        data: {
          journeyId: created.id,
          userId,
          event: 'JOURNEY_CREATED',
          metadata: { status: initialStatus },
        },
      });

      return created;
    });

    if (initialStatus === 'ACTIVE' || initialStatus === 'SCHEDULED') {
      await groupsService.autoAssignGroup(
        userId,
        journey.id,
        journey.category,
        journey.name
      );
      if (input.schedule) {
        await commitmentsService.generateSessionsForJourney(journey.id);
      }

      // Send immediate push confirmation encouraging Day-1 kickoff today
      const pushTitle =
        initialStatus === 'ACTIVE'
          ? 'Your journey is live!'
          : 'Journey scheduled';
      const pushBody =
        initialStatus === 'ACTIVE'
          ? `"${journey.name}" starts today. Tap Start Session whenever you're ready.`
          : `"${journey.name}" is lined up. We'll notify you before Day 1.`;

      fcmService
        .sendToUser(userId, pushTitle, pushBody, {
          actionRoute: '/home',
          data: { journeyId: journey.id, type: 'journey_created' },
        })
        .catch(() => {});
    }

    logger.info(
      `Created journey ${journey.id} with status ${initialStatus} for user ${userId}`
    );

    return this.getJourneyById(journey.id, userId);
  }

  async getActiveJourney(userId: string) {
    const journey = await prisma.journey.findFirst({
      where: {
        userId,
        status: { in: ['ACTIVE', 'PAUSED'] },
      },
      include: {
        schedule: {
          include: { days: true },
        },
        group: {
          include: {
            members: {
              take: 5,
              include: {
                user: { select: { id: true, name: true, firstName: true, avatarUrl: true } },
              },
            },
            _count: { select: { members: true } },
          },
        },
        sessions: {
          where: {
            status: { in: ['SCHEDULED', 'IN_PROGRESS'] },
            scheduledDate: { gte: new Date(Date.now() - 2 * 60 * 60 * 1000) },
          },
          orderBy: { scheduledDate: 'asc' },
          take: 3,
        },
      },
    });

    if (!journey) {
      return null;
    }

    const totalDays = Math.ceil(
      (new Date(journey.targetCompletionDate).getTime() -
        new Date(journey.startDate).getTime()) /
        (1000 * 60 * 60 * 24)
    );
    const daysPassed = Math.max(
      0,
      Math.ceil(
        (Date.now() - new Date(journey.startDate).getTime()) /
          (1000 * 60 * 60 * 24)
      )
    );
    const daysRemaining = Math.max(0, totalDays - daysPassed);

    const completedSessions = await prisma.session.count({
      where: { journeyId: journey.id, status: 'COMPLETED' },
    });

    const totalSessions = await prisma.session.count({
      where: { journeyId: journey.id },
    });

    const progressPercentage =
      totalSessions > 0 ? Math.round((completedSessions / totalSessions) * 100) : 0;

    return {
      ...journey,
      stats: {
        totalDays,
        daysPassed,
        daysRemaining,
        completedSessions,
        totalSessions,
        progressPercentage,
      },
    };
  }

  async getJourneyById(journeyId: string, userId: string) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId },
      include: {
        schedule: {
          include: { days: true },
        },
        group: true,
        updates: {
          orderBy: { createdAt: 'desc' },
          take: 10,
        },
        sessions: {
          orderBy: { scheduledDate: 'desc' },
          take: 10,
        },
      },
    });

    if (!journey) {
      throw new NotFoundError('Journey not found');
    }

    return journey;
  }

  async getQueuedJourneys(userId: string) {
    return prisma.journey.findMany({
      where: {
        userId,
        status: 'QUEUED',
      },
      include: {
        schedule: {
          include: { days: true },
        },
      },
      orderBy: { createdAt: 'asc' },
    });
  }

  async signCommitment(
    journeyId: string,
    userId: string,
    input: SignCommitmentInput
  ) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId },
    });

    if (!journey) {
      throw new NotFoundError('Journey not found');
    }

    await prisma.journey.update({
      where: { id: journeyId },
      data: {
        commitmentSignedAt: new Date(),
        status: 'ACTIVE',
      },
    });

    await prisma.journeyHistory.create({
      data: {
        journeyId,
        userId,
        event: 'COMMITMENT_SIGNED',
        metadata: input.commitmentStatement
          ? { commitmentStatement: input.commitmentStatement }
          : undefined,
      },
    });

    await groupsService.autoAssignGroup(
      userId,
      journey.id,
      journey.category,
      journey.name
    );
    await commitmentsService.generateSessionsForJourney(journey.id);

    return this.getJourneyById(journey.id, userId);
  }

  async pauseJourney(
    journeyId: string,
    userId: string,
    input: PauseJourneyInput
  ) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId, status: 'ACTIVE' },
    });

    if (!journey) {
      throw new BadRequestError('Only active journeys can be paused');
    }

    const now = new Date();
    await prisma.$transaction([
      prisma.journey.update({
        where: { id: journeyId },
        data: {
          status: 'PAUSED',
          pauseReason: input.reason,
          pausedAt: now,
        },
      }),
      prisma.journeyPause.create({
        data: {
          journeyId,
          userId,
          reason: input.reason,
          pausedAt: now,
        },
      }),
      prisma.journeyHistory.create({
        data: {
          journeyId,
          userId,
          event: 'JOURNEY_PAUSED',
          metadata: { reason: input.reason, notes: input.notes },
        },
      }),
    ]);

    logger.info(`Journey paused: ${journeyId} (Reason: ${input.reason})`);
    return this.getJourneyById(journeyId, userId);
  }

  async resumeJourney(journeyId: string, userId: string) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId, status: 'PAUSED' },
    });

    if (!journey) {
      throw new BadRequestError('Only paused journeys can be resumed');
    }

    const latestPause = await prisma.journeyPause.findFirst({
      where: { journeyId, resumedAt: null },
      orderBy: { pausedAt: 'desc' },
    });

    const now = new Date();
    if (latestPause) {
      await prisma.journeyPause.update({
        where: { id: latestPause.id },
        data: { resumedAt: now },
      });
    }

    await prisma.journey.update({
      where: { id: journeyId },
      data: {
        status: 'ACTIVE',
        pauseReason: null,
        pausedAt: null,
      },
    });

    await prisma.journeyHistory.create({
      data: {
        journeyId,
        userId,
        event: 'JOURNEY_RESUMED',
      },
    });

    await commitmentsService.generateSessionsForJourney(journeyId);

    logger.info(`Journey resumed: ${journeyId}`);
    return this.getJourneyById(journeyId, userId);
  }

  async extendJourney(
    journeyId: string,
    userId: string,
    input: ExtendJourneyInput
  ) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId, status: { in: ['ACTIVE', 'PAUSED'] } },
    });

    if (!journey) {
      throw new BadRequestError('Only active or paused journeys can be extended');
    }

    const newTargetDate = new Date(input.newTargetDate);
    if (newTargetDate <= journey.targetCompletionDate) {
      throw new BadRequestError(
        'New target date must be later than current target date'
      );
    }

    await prisma.journey.update({
      where: { id: journeyId },
      data: { targetCompletionDate: newTargetDate },
    });

    await prisma.journeyHistory.create({
      data: {
        journeyId,
        userId,
        event: 'JOURNEY_EXTENDED',
        metadata: {
          previousTargetDate: journey.targetCompletionDate.toISOString(),
          newTargetDate: newTargetDate.toISOString(),
          reason: input.reason,
        },
      },
    });

    await commitmentsService.generateSessionsForJourney(journeyId);

    return this.getJourneyById(journeyId, userId);
  }

  async completeJourney(
    journeyId: string,
    userId: string,
    input: CompleteJourneyInput
  ) {
    const journey = await prisma.journey.findFirst({
      where: { id: journeyId, userId, status: { in: ['ACTIVE', 'PAUSED'] } },
    });

    if (!journey) {
      throw new BadRequestError(
        'Only active or paused journeys can be marked as completed'
      );
    }

    const completedSessions = await prisma.session.count({
      where: { journeyId, status: 'COMPLETED' },
    });
    const totalSessions = await prisma.session.count({
      where: { journeyId },
    });

    const consistencyRate =
      totalSessions > 0 ? (completedSessions / totalSessions) * 100 : 100;
    const durationDays = Math.ceil(
      (Date.now() - new Date(journey.startDate).getTime()) /
        (1000 * 60 * 60 * 24)
    );

    const result = await prisma.$transaction(async (tx) => {
      const updated = await tx.journey.update({
        where: { id: journeyId },
        data: {
          status: 'COMPLETED',
          completedAt: new Date(),
          completionOutcome: input.outcome ?? 'YES',
          proudAccomplishment:
            input.proudAccomplishment ?? input.reflectionNotes,
          biggestLesson: input.biggestLesson,
        },
      });

      await tx.journeyHistory.create({
        data: {
          journeyId,
          userId,
          event: 'JOURNEY_COMPLETED',
          metadata: {
            durationDays,
            sessionsCompleted: completedSessions,
            consistencyRate: Math.round(consistencyRate),
            outcome: input.outcome ?? 'YES',
          },
        },
      });

      const nextQueued = await tx.journey.findFirst({
        where: { userId, status: 'QUEUED' },
        orderBy: { createdAt: 'asc' },
      });

      return { journey: updated, nextQueued };
    });

    logger.info(`Journey completed: ${journeyId}`);

    return {
      journey: result.journey,
      stats: {
        durationDays,
        completedSessions,
        consistencyRate: Math.round(consistencyRate),
      },
      nextQueued: result.nextQueued,
    };
  }

  async cancelJourney(journeyId: string, userId: string, reason?: string) {
    const journey = await prisma.journey.findFirst({
      where: {
        id: journeyId,
        userId,
        status: { in: ['ACTIVE', 'PAUSED', 'QUEUED', 'SCHEDULED'] },
      },
    });

    if (!journey) {
      throw new NotFoundError('Journey not found');
    }

    const updated = await prisma.journey.update({
      where: { id: journeyId },
      data: {
        status: 'CANCELLED',
        cancelledAt: new Date(),
        cancelReason: reason,
      },
    });

    await prisma.journeyHistory.create({
      data: {
        journeyId,
        userId,
        event: 'JOURNEY_CANCELLED',
        metadata: { reason },
      },
    });

    logger.info(`Journey cancelled: ${journeyId}`);
    return updated;
  }
}

export const journeysService = new JourneysService();

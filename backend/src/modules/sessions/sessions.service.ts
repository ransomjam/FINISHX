import { prisma } from '../../database/prisma';
import { BadRequestError, NotFoundError } from '../../common/errors/app-error';
import { logger } from '../../common/logger';
import { aiCoachService } from '../ai-coach/ai-coach.service';
import {
  StartSessionInput,
  EndSessionInput,
  ReflectSessionInput,
  SkipSessionInput,
  ListSessionsQuery,
} from './sessions.schema';

export class SessionsService {
  async getUpcomingSession(userId: string) {
    const activeJourney = await prisma.journey.findFirst({
      where: {
        userId,
        status: 'ACTIVE',
      },
      select: { id: true, name: true },
    });

    if (!activeJourney) {
      return null;
    }

    const inProgress = await prisma.session.findFirst({
      where: {
        journeyId: activeJourney.id,
        status: 'IN_PROGRESS',
      },
      include: {
        journey: { select: { id: true, name: true } },
      },
    });

    if (inProgress) {
      return inProgress;
    }

    return prisma.session.findFirst({
      where: {
        journeyId: activeJourney.id,
        status: 'SCHEDULED',
        scheduledDate: { gte: new Date(Date.now() - 2 * 60 * 60 * 1000) },
      },
      orderBy: { scheduledDate: 'asc' },
      include: {
        journey: { select: { id: true, name: true } },
      },
    });
  }

  async listSessions(userId: string, query: ListSessionsQuery) {
    const where: any = { userId };

    if (query.journeyId) where.journeyId = query.journeyId;
    if (query.status) where.status = query.status;
    if (query.from || query.to) {
      where.scheduledDate = {};
      if (query.from) where.scheduledDate.gte = new Date(query.from);
      if (query.to) where.scheduledDate.lte = new Date(query.to);
    }

    const limit = query.limit || 20;
    const page = query.page || 1;
    const skip = (page - 1) * limit;

    const [total, sessions] = await Promise.all([
      prisma.session.count({ where }),
      prisma.session.findMany({
        where,
        include: {
          reflection: true,
          journey: { select: { id: true, name: true } },
        },
        orderBy: { scheduledDate: 'desc' },
        skip,
        take: limit,
      }),
    ]);

    return {
      sessions,
      meta: {
        total,
        page,
        limit,
        totalPages: Math.ceil(total / limit),
      },
    };
  }

  async startActiveSession(userId: string, plannedMinutes = 60) {
    const activeJourney = await prisma.journey.findFirst({
      where: { userId, status: { in: ['ACTIVE', 'PAUSED'] } },
      orderBy: { createdAt: 'desc' },
    });
    if (!activeJourney) {
      return null;
    }

    const now = new Date();
    const todayStart = new Date(now);
    todayStart.setHours(0, 0, 0, 0);
    const todayEnd = new Date(now);
    todayEnd.setHours(23, 59, 59, 999);

    const existingInProgress = await prisma.session.findFirst({
      where: {
        journeyId: activeJourney.id,
        userId,
        status: 'IN_PROGRESS',
      },
    });
    if (existingInProgress) {
      return existingInProgress;
    }

    // Only consume a scheduled session if it is scheduled for TODAY — never eat future days!
    const existingToday = await prisma.session.findFirst({
      where: {
        journeyId: activeJourney.id,
        userId,
        status: 'SCHEDULED',
        scheduledDate: { gte: todayStart, lte: todayEnd },
      },
      orderBy: { scheduledDate: 'asc' },
    });

    if (existingToday) {
      return prisma.session.update({
        where: { id: existingToday.id },
        data: { status: 'IN_PROGRESS', startedAt: now },
      });
    }

    const dur = Math.max(15, Math.min(180, Number(plannedMinutes) || 60));
    const end = new Date(now.getTime() + dur * 60 * 1000);
    return prisma.session.create({
      data: {
        journeyId: activeJourney.id,
        userId,
        scheduledDate: now,
        plannedStartHour: now.getHours(),
        plannedStartMinute: now.getMinutes(),
        plannedEndHour: end.getHours(),
        plannedEndMinute: end.getMinutes(),
        plannedDurationMinutes: dur,
        status: 'IN_PROGRESS',
        startedAt: now,
      },
    });
  }

  async endActiveSession(userId: string) {
    const now = new Date();
    const inProgress = await prisma.session.findMany({
      where: { userId, status: 'IN_PROGRESS' },
      include: { journey: { select: { name: true, groupId: true } } },
    });
    for (const s of inProgress) {
      const actualMins = s.startedAt
        ? Math.max(1, Math.round((now.getTime() - s.startedAt.getTime()) / 60000))
        : s.plannedDurationMinutes;
      await prisma.session.update({
        where: { id: s.id },
        data: {
          status: 'COMPLETED',
          endedAt: now,
          actualDurationMinutes: actualMins,
        },
      });
      if (s.journey.groupId) {
        aiCoachService
          .onSessionCompleted(s.journey.groupId, userId, s.journey.name, actualMins)
          .catch(() => {});
      }
    }
    return { completedCount: inProgress.length };
  }

  async startSession(sessionId: string, userId: string, input: StartSessionInput) {
    const session = await prisma.session.findFirst({
      where: { id: sessionId, userId },
      include: { journey: true },
    });

    if (!session) {
      throw new NotFoundError('Session not found');
    }

    if (session.status === 'COMPLETED') {
      throw new BadRequestError('Session is already completed');
    }

    const startedAt = input.startedAt ? new Date(input.startedAt) : new Date();

    const updated = await prisma.session.update({
      where: { id: sessionId },
      data: {
        status: 'IN_PROGRESS',
        startedAt,
      },
      include: { journey: true },
    });

    logger.info(`Session started: ${sessionId} for user ${userId}`);
    return updated;
  }

  async endSession(sessionId: string, userId: string, input: EndSessionInput) {
    const session = await prisma.session.findFirst({
      where: { id: sessionId, userId },
      include: { journey: true },
    });

    if (!session) {
      throw new NotFoundError('Session not found');
    }

    if (session.status === 'COMPLETED') {
      throw new BadRequestError('Session has already been completed');
    }

    const endedAt = input.completedAt ? new Date(input.completedAt) : new Date();

    await prisma.$transaction(async (tx) => {
      await tx.session.update({
        where: { id: sessionId },
        data: {
          status: 'COMPLETED',
          endedAt,
          actualDurationMinutes: input.actualDurationMinutes,
        },
      });

      if (input.feeling || input.notes) {
        await tx.sessionReflection.upsert({
          where: { sessionId },
          update: {
            feeling: input.feeling || 'GOOD',
            note: input.notes,
          },
          create: {
            sessionId,
            journeyId: session.journeyId,
            userId,
            feeling: input.feeling || 'GOOD',
            note: input.notes,
          },
        });
      }

      if (session.journey.groupId) {
        const user = await tx.user.findUnique({
          where: { id: userId },
          select: { name: true, firstName: true },
        });

        await tx.feedActivity.create({
          data: {
            groupId: session.journey.groupId,
            userId,
            type: 'SESSION_COMPLETED',
            message: `${user?.firstName || user?.name || 'A member'} completed their scheduled session.`,
            detailText: `Finished ${input.actualDurationMinutes} minutes on "${session.journey.name}".`,
          },
        });
      }
    });

    logger.info(`Session ended: ${sessionId} (${input.actualDurationMinutes}m)`);

    if (session.journey.groupId) {
      aiCoachService
        .onSessionCompleted(
          session.journey.groupId,
          userId,
          session.journey.name,
          input.actualDurationMinutes
        )
        .catch(() => {});
    }

    return prisma.session.findUnique({
      where: { id: sessionId },
      include: {
        reflection: true,
        journey: { select: { id: true, name: true } },
      },
    });
  }

  async reflectSession(
    sessionId: string,
    userId: string,
    input: ReflectSessionInput
  ) {
    const session = await prisma.session.findFirst({
      where: { id: sessionId, userId },
      include: { reflection: true },
    });

    if (!session) {
      throw new NotFoundError('Session not found');
    }

    if (session.reflection) {
      return prisma.sessionReflection.update({
        where: { id: session.reflection.id },
        data: {
          feeling: input.feeling,
          note: input.notes,
        },
      });
    }

    return prisma.sessionReflection.create({
      data: {
        sessionId,
        journeyId: session.journeyId,
        userId,
        feeling: input.feeling,
        note: input.notes,
      },
    });
  }

  async skipSession(sessionId: string, userId: string, _input: SkipSessionInput) {
    const session = await prisma.session.findFirst({
      where: { id: sessionId, userId },
    });

    if (!session) {
      throw new NotFoundError('Session not found');
    }

    return prisma.session.update({
      where: { id: sessionId },
      data: {
        status: 'CANCELLED',
      },
    });
  }
}

export const sessionsService = new SessionsService();

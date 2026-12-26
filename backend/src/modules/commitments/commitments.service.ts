import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';

export class CommitmentsService {
  /**
   * Generates upcoming sessions for a journey based on its active commitment schedule.
   * Idempotent: checks for existing sessions on the given scheduled date/start time.
   */
  async generateSessionsForJourney(
    journeyId: string,
    horizonDays = 28
  ): Promise<number> {
    const journey = await prisma.journey.findUnique({
      where: { id: journeyId },
      include: {
        schedule: {
          include: {
            days: true,
          },
        },
      },
    });

    if (
      !journey ||
      !journey.schedule ||
      journey.schedule.days.length === 0 ||
      (journey.status !== 'ACTIVE' && journey.status !== 'SCHEDULED')
    ) {
      return 0;
    }

    const schedule = journey.schedule;
    const now = new Date();
    const startDate = new Date(journey.startDate);
    const targetDate = new Date(journey.targetCompletionDate);

    const cursor = new Date(Math.max(now.getTime(), startDate.getTime()));
    cursor.setHours(0, 0, 0, 0);

    const endDate = new Date(cursor);
    endDate.setDate(endDate.getDate() + horizonDays);
    const finalDate = new Date(Math.min(targetDate.getTime(), endDate.getTime()));

    let createdCount = 0;

    const dayMap = new Map<number, (typeof schedule.days)[number]>();
    for (const d of schedule.days) {
      dayMap.set(d.weekday, d);
    }

    const daysToScan = Math.ceil(
      (finalDate.getTime() - cursor.getTime()) / (1000 * 60 * 60 * 24)
    );

    for (let i = 0; i <= daysToScan; i++) {
      const current = new Date(cursor);
      current.setDate(current.getDate() + i);

      // JS getDay(): 0 = Sun, 1 = Mon ... 6 = Sat -> ISO weekday 1..7
      const jsDay = current.getDay();
      const isoDay = jsDay === 0 ? 7 : jsDay;

      const dayConfig = dayMap.get(isoDay);
      if (!dayConfig) continue;

      const scheduledDate = new Date(current);
      scheduledDate.setHours(dayConfig.startHour, dayConfig.startMinute, 0, 0);

      if (scheduledDate.getTime() < now.getTime() - 1000 * 60 * 60 * 2) {
        continue;
      }

      const dayStart = new Date(current);
      dayStart.setHours(0, 0, 0, 0);
      const dayEnd = new Date(current);
      dayEnd.setHours(23, 59, 59, 999);

      const existing = await prisma.session.findFirst({
        where: {
          journeyId: journey.id,
          scheduledDate: {
            gte: dayStart,
            lte: dayEnd,
          },
          plannedStartHour: dayConfig.startHour,
          plannedStartMinute: dayConfig.startMinute,
        },
      });

      if (!existing) {
        await prisma.session.create({
          data: {
            journeyId: journey.id,
            userId: journey.userId,
            scheduledDate,
            plannedStartHour: dayConfig.startHour,
            plannedStartMinute: dayConfig.startMinute,
            plannedEndHour: dayConfig.endHour,
            plannedEndMinute: dayConfig.endMinute,
            plannedDurationMinutes: dayConfig.durationMinutes,
            status: 'SCHEDULED',
          },
        });
        createdCount++;
      }
    }

    logger.info(`Generated ${createdCount} sessions for journey ${journey.id}`);
    return createdCount;
  }
}

export const commitmentsService = new CommitmentsService();

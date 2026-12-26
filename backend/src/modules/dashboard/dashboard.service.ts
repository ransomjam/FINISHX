import { prisma } from '../../database/prisma';

export class DashboardService {
  async getDashboardData(userId: string) {
    const user = await prisma.user.findUnique({
      where: { id: userId },
      select: {
        id: true,
        name: true,
        firstName: true,
        email: true,
        avatarUrl: true,
        timezone: true,
      },
    });

    const activeJourney = await prisma.journey.findFirst({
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
            _count: { select: { members: true } },
          },
        },
      },
    });

    let nextSession = null;
    const thisWeek = { completed: 0, target: 0 };
    const consistency = { percentage: 0, label: 'Last 4 weeks' };
    let checkInDue = false;
    let completedSessions = 0;
    let totalSessions = 0;
    let progressPercentage = 0;

    if (activeJourney) {
      const [completedCount, totalCount] = await Promise.all([
        prisma.session.count({
          where: { journeyId: activeJourney.id, status: 'COMPLETED' },
        }),
        prisma.session.count({
          where: { journeyId: activeJourney.id },
        }),
      ]);

      completedSessions = completedCount;
      totalSessions = totalCount;
      progressPercentage =
        totalSessions > 0
          ? Math.round((completedSessions / totalSessions) * 100)
          : 0;

      const session = await prisma.session.findFirst({
        where: {
          journeyId: activeJourney.id,
          status: { in: ['IN_PROGRESS', 'SCHEDULED'] },
          scheduledDate: { gte: new Date(Date.now() - 2 * 60 * 60 * 1000) },
        },
        orderBy: { scheduledDate: 'asc' },
      });

      if (session) {
        const diffMs = new Date(session.scheduledDate).getTime() - Date.now();
        const diffHours = Math.floor(diffMs / (1000 * 60 * 60));
        const diffMins = Math.floor((diffMs % (1000 * 60 * 60)) / (1000 * 60));

        let countdown = 'Upcoming';
        if (diffMs <= 0) {
          countdown = 'Ready now';
        } else if (diffHours > 24) {
          countdown = `In ${Math.ceil(diffHours / 24)} days`;
        } else if (diffHours > 0) {
          countdown = `In ${diffHours}h ${diffMins}m`;
        } else {
          countdown = `In ${diffMins}m`;
        }

        nextSession = {
          id: session.id,
          title: `${activeJourney.name} Session`,
          scheduledDate: session.scheduledDate,
          plannedDurationMinutes: session.plannedDurationMinutes,
          status: session.status,
          countdown,
        };
      }

      const now = new Date();
      const day = now.getDay();
      const diff = now.getDate() - day + (day === 0 ? -6 : 1);
      const weekStart = new Date(now);
      weekStart.setDate(diff);
      weekStart.setHours(0, 0, 0, 0);

      const weekEnd = new Date(weekStart);
      weekEnd.setDate(weekEnd.getDate() + 7);

      const completedThisWeek = await prisma.session.count({
        where: {
          journeyId: activeJourney.id,
          status: 'COMPLETED',
          endedAt: { gte: weekStart, lt: weekEnd },
        },
      });

      thisWeek.completed = completedThisWeek;
      thisWeek.target = activeJourney.schedule?.days.length || 3;

      const fourWeeksAgo = new Date();
      fourWeeksAgo.setDate(fourWeeksAgo.getDate() - 28);

      const sessionsLast4Weeks = await prisma.session.findMany({
        where: {
          journeyId: activeJourney.id,
          scheduledDate: { gte: fourWeeksAgo },
        },
        select: { status: true },
      });

      if (sessionsLast4Weeks.length > 0) {
        const completed4Weeks = sessionsLast4Weeks.filter(
          (s) => s.status === 'COMPLETED'
        ).length;
        consistency.percentage = Math.round(
          (completed4Weeks / sessionsLast4Weeks.length) * 100
        );
      } else {
        consistency.percentage = progressPercentage;
      }

      const reflectionThisWeek = await prisma.weeklyReflection.findFirst({
        where: {
          journeyId: activeJourney.id,
          weekStartDate: { gte: weekStart },
        },
      });

      checkInDue = !reflectionThisWeek && new Date().getDay() === 0;
    }

    return {
      user: user ? { ...user, fullName: user.name } : null,
      activeJourney: activeJourney
        ? {
            id: activeJourney.id,
            name: activeJourney.name,
            title: activeJourney.name,
            category: activeJourney.category,
            resourceName: activeJourney.resourceName,
            resourceType: activeJourney.resourceType,
            startDate: activeJourney.startDate,
            targetCompletionDate: activeJourney.targetCompletionDate,
            status: activeJourney.status,
            progressPercentage,
            completedSessions,
            totalSessions,
            schedule: activeJourney.schedule,
          }
        : null,
      nextSession,
      thisWeek,
      consistency,
      group: activeJourney?.group
        ? {
            id: activeJourney.group.id,
            name: activeJourney.group.name,
            category: activeJourney.group.category,
            league: activeJourney.group.league,
            healthScore: activeJourney.group.healthScore,
            memberCount: activeJourney.group._count.members,
            members: activeJourney.group.members.map((m) => ({
              id: m.user.id,
              name: m.user.name,
              firstName: m.user.firstName,
              avatarUrl: m.user.avatarUrl,
            })),
          }
        : null,
      checkInDue,
    };
  }
}

export const dashboardService = new DashboardService();

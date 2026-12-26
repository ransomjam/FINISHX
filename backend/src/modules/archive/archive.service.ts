import { prisma } from '../../database/prisma';

export class ArchiveService {
  async getArchive(userId: string) {
    const [history, journeys] = await Promise.all([
      prisma.journeyHistory.findMany({
        where: { userId },
        orderBy: { createdAt: 'desc' },
      }),
      prisma.journey.findMany({
        where: {
          userId,
          status: { in: ['COMPLETED', 'CANCELLED'] },
        },
        include: {
          sessions: {
            select: { id: true, status: true, actualDurationMinutes: true },
          },
        },
        orderBy: { updatedAt: 'desc' },
      }),
    ]);

    const completedJourneys = journeys.filter((j) => j.status === 'COMPLETED');
    const totalSessions = journeys.reduce(
      (sum, j) => sum + j.sessions.filter((s) => s.status === 'COMPLETED').length,
      0
    );
    const totalMinutes = journeys.reduce(
      (sum, j) =>
        sum +
        j.sessions
          .filter((s) => s.status === 'COMPLETED')
          .reduce((sSum, s) => sSum + (s.actualDurationMinutes || 0), 0),
      0
    );

    return {
      stats: {
        completedCount: completedJourneys.length,
        cancelledCount: journeys.length - completedJourneys.length,
        totalSessions,
        totalHours: Math.round(totalMinutes / 60),
      },
      history,
      journeys: journeys.map((j) => {
        const completedCount = j.sessions.filter((s) => s.status === 'COMPLETED').length;
        const totalCount = j.sessions.length;
        const progressPercentage =
          totalCount > 0 ? Math.round((completedCount / totalCount) * 100) : 0;

        return {
          id: j.id,
          name: j.name,
          title: j.name,
          category: j.category,
          resourceName: j.resourceName,
          startDate: j.startDate,
          targetCompletionDate: j.targetCompletionDate,
          completedAt: j.completedAt,
          status: j.status,
          progressPercentage,
          completedSessions: completedCount,
          totalSessions: totalCount,
        };
      }),
    };
  }
}

export const archiveService = new ArchiveService();

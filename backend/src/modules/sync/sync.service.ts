import { prisma } from '../../database/prisma';
import { logger } from '../../common/logger';
import { SyncBatchInput, SyncEventInput } from './sync.schema';
import { sessionsService } from '../sessions/sessions.service';
import { journeysService } from '../journeys/journeys.service';
import { reflectionsService } from '../reflections/reflections.service';

export class SyncService {
  async processBatch(userId: string, input: SyncBatchInput) {
    const processedIds: string[] = [];
    const failedIds: { id: string; error: string }[] = [];

    for (const item of input.events) {
      try {
        const existing = await prisma.syncEvent.findUnique({
          where: {
            userId_clientEventId: {
              userId,
              clientEventId: item.id,
            },
          },
        });

        if (existing) {
          processedIds.push(item.id);
          continue;
        }

        await this.handleEvent(userId, item);

        const entityType =
          typeof item.payload.entityType === 'string'
            ? item.payload.entityType
            : item.eventType.split('.')[0] || 'unknown';
        const entityId =
          typeof item.payload.entityId === 'string'
            ? item.payload.entityId
            : typeof item.payload.sessionId === 'string'
              ? item.payload.sessionId
              : typeof item.payload.journeyId === 'string'
                ? item.payload.journeyId
                : item.id;

        await prisma.syncEvent.create({
          data: {
            clientEventId: item.id,
            deviceId: item.deviceId,
            userId,
            eventType: item.eventType,
            entityType,
            entityId,
            clientTimestamp: new Date(item.clientTimestamp),
            payload: item.payload,
            status: 'PROCESSED',
          },
        });

        processedIds.push(item.id);
      } catch (err: any) {
        logger.error(`Error processing sync event ${item.id} (${item.eventType}):`, err);
        const errorMsg = err?.message || 'Processing failed';
        failedIds.push({ id: item.id, error: errorMsg });

        await prisma.syncEvent
          .upsert({
            where: {
              userId_clientEventId: {
                userId,
                clientEventId: item.id,
              },
            },
            update: { status: 'REJECTED', error: errorMsg },
            create: {
              clientEventId: item.id,
              deviceId: item.deviceId,
              userId,
              eventType: item.eventType,
              entityType:
                typeof item.payload.entityType === 'string'
                  ? item.payload.entityType
                  : 'unknown',
              entityId:
                typeof item.payload.entityId === 'string'
                  ? item.payload.entityId
                  : item.id,
              clientTimestamp: new Date(item.clientTimestamp),
              payload: item.payload,
              status: 'REJECTED',
              error: errorMsg,
            },
          })
          .catch(() => {});
      }
    }

    return {
      success: true,
      processedCount: processedIds.length,
      failedCount: failedIds.length,
      processedIds,
      failedIds,
      serverTime: new Date().toISOString(),
    };
  }

  private async handleEvent(userId: string, item: SyncEventInput): Promise<void> {
    const { eventType, payload } = item;

    switch (eventType) {
      case 'session.start':
        if (payload.sessionId) {
          await sessionsService.startSession(payload.sessionId, userId, {
            startedAt: payload.startedAt || item.clientTimestamp,
          });
        }
        break;

      case 'session.end':
        if (payload.sessionId) {
          await sessionsService.endSession(payload.sessionId, userId, {
            actualDurationMinutes:
              payload.actualDurationMinutes || payload.durationMinutes || 25,
            completedAt: payload.completedAt || item.clientTimestamp,
            notes: payload.notes,
            feeling: payload.feeling,
          });
        }
        break;

      case 'journey.pause':
        if (payload.journeyId) {
          await journeysService.pauseJourney(payload.journeyId, userId, {
            reason: payload.reason || 'OTHER',
            notes: payload.notes,
          });
        }
        break;

      case 'reflection.weekly':
        if (payload.journeyId) {
          await reflectionsService.submitWeeklyReflection(userId, {
            journeyId: payload.journeyId,
            completedCommitments: payload.completedCommitments || 'YES',
            biggestWin: payload.biggestWin || 'Completed focus goals',
            biggestChallenge: payload.biggestChallenge || 'Time management',
            nextWeekFocus: payload.nextWeekFocus || 'Keep momentum',
            weekNumber: payload.weekNumber,
          });
        }
        break;

      case 'course.follow':
      case 'course.unfollow':
      case 'course.week_completed':
      case 'course.week_uncompleted':
        logger.info(
          `Processed course progress sync event ${eventType} for user ${userId}: ${JSON.stringify(payload)}`
        );
        break;

      default:
        logger.info(`Unknown or informational sync event: ${eventType}`);
        break;
    }
  }
}

export const syncService = new SyncService();

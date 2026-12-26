import { z } from 'zod';
import { journeyCategoryEnum } from '../journeys/journeys.schema';

export const reactionTypeEnum = z.enum([
  'APPLAUSE',
  'FIRE',
  'STRENGTH',
  'CELEBRATION',
]);

export const feedActivityTypeEnum = z.enum([
  'SESSION_COMPLETED',
  'CONSISTENCY_STREAK',
  'WEEKLY_COMMITMENT_COMPLETED',
  'PROGRESS_SHARED',
  'JOURNEY_COMPLETED',
]);

export const createGroupSchema = z.object({
  name: z
    .string()
    .trim()
    .min(2, 'Group name must be at least 2 characters')
    .max(80, 'Group name is too long'),
  description: z.string().trim().max(300).optional(),
  category: journeyCategoryEnum.optional(),
});

export const addReactionSchema = z.object({
  reactionType: reactionTypeEnum.default('FIRE'),
});

export const sendGroupMessageSchema = z.object({
  content: z
    .string()
    .trim()
    .min(1, 'Message cannot be empty')
    .max(1000, 'Message is too long'),
});

export const createGroupActivitySchema = z.object({
  type: feedActivityTypeEnum.default('PROGRESS_SHARED'),
  message: z.string().trim().min(1).max(300),
  detailText: z.string().trim().max(1000).optional(),
});

export type CreateGroupInput = z.infer<typeof createGroupSchema>;
export type AddReactionInput = z.infer<typeof addReactionSchema>;
export type SendGroupMessageInput = z.infer<typeof sendGroupMessageSchema>;
export type CreateGroupActivityInput = z.infer<typeof createGroupActivitySchema>;

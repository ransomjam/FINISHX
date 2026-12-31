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
  isPublic: z.boolean().optional().default(true),
  memberIdentifiers: z.array(z.string().trim().min(1).max(120)).max(20).optional(),
});

export const addGroupMemberSchema = z.object({
  identifier: z
    .string()
    .trim()
    .min(2, 'Enter an email or username')
    .max(120, 'Identifier is too long'),
});

export const createGroupTaskSchema = z
  .object({
    title: z
      .string()
      .trim()
      .min(2, 'Task title must be at least 2 characters')
      .max(160, 'Task title is too long')
      .optional(),
    titles: z
      .array(
        z
          .string()
          .trim()
          .min(2, 'Each task must be at least 2 characters')
          .max(160, 'Task title is too long')
      )
      .min(1)
      .max(15)
      .optional(),
    description: z.string().trim().max(400).optional(),
    assignedToUserId: z.string().trim().min(1).optional().nullable(),
    assignedToIdentifier: z.string().trim().min(2).max(120).optional().nullable(),
    dueDate: z.string().datetime().optional().nullable(),
  })
  .refine((data) => Boolean(data.title) || Boolean(data.titles && data.titles.length > 0), {
    message: 'Provide at least one task title',
  });

export const updateGroupTaskSchema = z.object({
  status: z.enum(['PENDING', 'COMPLETED']),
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
export type AddGroupMemberInput = z.infer<typeof addGroupMemberSchema>;
export type CreateGroupTaskInput = z.infer<typeof createGroupTaskSchema>;
export type UpdateGroupTaskInput = z.infer<typeof updateGroupTaskSchema>;
export type AddReactionInput = z.infer<typeof addReactionSchema>;
export type SendGroupMessageInput = z.infer<typeof sendGroupMessageSchema>;
export type CreateGroupActivityInput = z.infer<typeof createGroupActivitySchema>;

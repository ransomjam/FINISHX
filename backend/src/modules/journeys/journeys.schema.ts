import { z } from 'zod';

export const journeyCategoryEnum = z.enum([
  'DATA_SCIENCE',
  'SOFTWARE_ENGINEERING',
  'CYBERSECURITY',
  'PRODUCT_MANAGEMENT',
  'MARKETING',
  'ENTREPRENEURSHIP',
  'PERSONAL_DEVELOPMENT',
  'LANGUAGES',
  'FITNESS',
  'OTHER',
]);

export const resourceTypeEnum = z.enum([
  'UDEMY',
  'COURSERA',
  'YOUTUBE',
  'BOOK',
  'COACH_OR_MENTOR',
  'PERSONAL_STUDY_PLAN',
  'OTHER',
]);

export const pauseReasonEnum = z.enum([
  'VACATION',
  'ILLNESS',
  'FAMILY_COMMITMENTS',
  'WORK_COMMITMENTS',
  'EXAMS',
  'OTHER',
]);

export const completionOutcomeEnum = z.enum(['YES', 'PARTIALLY', 'NOT_YET']);

export const commitmentDaySchema = z.object({
  dayOfWeek: z.number().int().min(1).max(7).optional(),
  weekday: z.number().int().min(1).max(7).optional(),
  startTime: z
    .string()
    .regex(/^([0-1]?[0-9]|2[0-3]):[0-5][0-9]$/, 'Format HH:MM required')
    .optional(),
  startHour: z.number().int().min(0).max(23).optional(),
  startMinute: z.number().int().min(0).max(59).optional(),
  endHour: z.number().int().min(0).max(23).optional(),
  endMinute: z.number().int().min(0).max(59).optional(),
  durationMinutes: z.number().int().positive().default(60),
});

export const commitmentScheduleInputSchema = z.object({
  sessionDurationMinutes: z.number().int().positive().default(60),
  preferredTime: z.string().optional(),
  days: z.array(commitmentDaySchema).min(1, 'At least one commitment day is required'),
});

export const createJourneySchema = z.object({
  title: z.string().min(3, 'Title must be at least 3 characters').max(150).optional(),
  name: z.string().min(3, 'Name must be at least 3 characters').max(150).optional(),
  category: journeyCategoryEnum.default('DATA_SCIENCE'),
  resourceTitle: z.string().max(200).optional(),
  resourceName: z.string().max(200).optional(),
  resourceType: resourceTypeEnum.default('COURSERA'),
  resourceUrl: z.string().url().or(z.literal('')).optional(),
  startDate: z.string().datetime().or(z.string().regex(/^\d{4}-\d{2}-\d{2}$/)),
  targetDate: z.string().datetime().or(z.string().regex(/^\d{4}-\d{2}-\d{2}$/)).optional(),
  targetCompletionDate: z.string().datetime().or(z.string().regex(/^\d{4}-\d{2}-\d{2}$/)).optional(),
  forceQueue: z.boolean().default(false),
  schedule: commitmentScheduleInputSchema.optional(),
});

export const updateJourneySchema = z.object({
  title: z.string().min(3).max(150).optional(),
  name: z.string().min(3).max(150).optional(),
  resourceTitle: z.string().max(200).optional(),
  resourceName: z.string().max(200).optional(),
  resourceType: resourceTypeEnum.optional(),
  resourceUrl: z.string().url().or(z.literal('')).optional(),
  targetDate: z.string().datetime().or(z.string().regex(/^\d{4}-\d{2}-\d{2}$/)).optional(),
});

export const signCommitmentSchema = z.object({
  commitmentStatement: z.string().min(5, 'Commitment statement is required').optional(),
});

export const pauseJourneySchema = z.object({
  reason: pauseReasonEnum.default('OTHER'),
  notes: z.string().max(500).optional(),
});

export const extendJourneySchema = z.object({
  newTargetDate: z.string().datetime().or(z.string().regex(/^\d{4}-\d{2}-\d{2}$/)),
  reason: z.string().max(500).optional(),
});

export const completeJourneySchema = z.object({
  outcome: completionOutcomeEnum.default('YES'),
  proudAccomplishment: z.string().max(2000).optional(),
  biggestLesson: z.string().max(2000).optional(),
  reflectionNotes: z.string().max(2000).optional(),
});

export type CreateJourneyInput = z.infer<typeof createJourneySchema>;
export type UpdateJourneyInput = z.infer<typeof updateJourneySchema>;
export type SignCommitmentInput = z.infer<typeof signCommitmentSchema>;
export type PauseJourneyInput = z.infer<typeof pauseJourneySchema>;
export type ExtendJourneyInput = z.infer<typeof extendJourneySchema>;
export type CompleteJourneyInput = z.infer<typeof completeJourneySchema>;

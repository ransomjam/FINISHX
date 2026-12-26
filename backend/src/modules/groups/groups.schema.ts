import { z } from 'zod';

export const reactionTypeEnum = z.enum([
  'APPLAUSE',
  'FIRE',
  'STRENGTH',
  'CELEBRATION',
]);

export const addReactionSchema = z.object({
  reactionType: reactionTypeEnum.default('FIRE'),
});

export type AddReactionInput = z.infer<typeof addReactionSchema>;

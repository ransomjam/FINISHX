import { z } from 'zod';

const avatarUrlSchema = z
  .string()
  .max(350000, 'Avatar image is too large')
  .refine(
    (val) =>
      val.startsWith('https://') ||
      val.startsWith('http://') ||
      val.startsWith('data:image/'),
    'Avatar must be a valid image URL or base64 data URI'
  );

export const updateProfileSchema = z.object({
  fullName: z.string().min(2).max(100).trim().optional(),
  timezone: z.string().min(1).optional(),
  avatarUrl: avatarUrlSchema.nullable().optional(),
});

export const updateTimezoneSchema = z.object({
  timezone: z.string().min(1, 'Timezone is required'),
});

export type UpdateProfileInput = z.infer<typeof updateProfileSchema>;
export type UpdateTimezoneInput = z.infer<typeof updateTimezoneSchema>;

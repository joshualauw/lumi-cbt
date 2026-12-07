import { z } from 'zod';

export type ThoughtField = 'situation' | 'anxiousThought' | 'rating';
export type ThoughtFieldErrors = Partial<Record<ThoughtField, string>>;

export type ValidationResult<T> =
  { success: true; data: T } | { success: false; errors: ThoughtFieldErrors };

const requiredText = (message: string) => z.string({ error: message }).trim().min(1, message);

/** The two text fields, used when capturing and when editing. */
export const thoughtTextSchema = z.object({
  situation: requiredText('Describe the situation'),
  anxiousThought: requiredText('Write the thought'),
});

/** A new thought also needs its first belief rating, a whole number from 0 to 10. */
export const newThoughtSchema = thoughtTextSchema.extend({
  rating: z
    .number({ error: 'Choose a rating' })
    .int({ error: 'Choose a rating' })
    .min(0, { error: 'Choose a rating from 0 to 10' })
    .max(10, { error: 'Choose a rating from 0 to 10' }),
});

export type ThoughtTextInput = z.infer<typeof thoughtTextSchema>;
export type NewThoughtFormInput = z.infer<typeof newThoughtSchema>;

function validate<T>(schema: z.ZodType<T>, values: unknown): ValidationResult<T> {
  const result = schema.safeParse(values);
  if (result.success) {
    return { success: true, data: result.data };
  }

  const errors: ThoughtFieldErrors = {};
  for (const issue of result.error.issues) {
    const field = issue.path[0] as ThoughtField;
    // Keep the first message per field.
    errors[field] ??= issue.message;
  }
  return { success: false, errors };
}

export const validateThoughtText = (values: unknown) => validate(thoughtTextSchema, values);
export const validateNewThought = (values: unknown) => validate(newThoughtSchema, values);

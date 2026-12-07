import { useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, TextInput, View } from 'react-native';

import { ScreenHeader } from '@/shared/components/screen-header';
import { colors, minTouchTarget, spacing, typography } from '@/theme';

import {
  validateNewThought,
  validateThoughtText,
  type NewThoughtFormInput,
  type ThoughtFieldErrors,
  type ThoughtTextInput,
} from '../data/thought-input';
import { RATING_DEFAULT, RatingPicker } from './rating-picker';

type ThoughtFormProps = (
  | { mode: 'create'; onSubmit: (values: NewThoughtFormInput) => void }
  // Editing never changes the rating, so it is neither shown nor submitted.
  | { mode: 'edit'; onSubmit: (values: ThoughtTextInput) => void }
) & {
  /** Text to start from when editing. */
  initial?: ThoughtTextInput;
  onCancel: () => void;
};

/** One form for capturing and editing a thought. Editing hides the rating. */
export function ThoughtForm(props: ThoughtFormProps) {
  const { initial, onCancel } = props;
  const [situation, setSituation] = useState(initial?.situation ?? '');
  const [anxiousThought, setAnxiousThought] = useState(initial?.anxiousThought ?? '');
  const [rating, setRating] = useState(RATING_DEFAULT);
  const [errors, setErrors] = useState<ThoughtFieldErrors>({});

  const isCreate = props.mode === 'create';

  function handleSave() {
    if (props.mode === 'create') {
      const result = validateNewThought({ situation, anxiousThought, rating });
      if (!result.success) return setErrors(result.errors);
      setErrors({});
      props.onSubmit(result.data);
    } else {
      const result = validateThoughtText({ situation, anxiousThought });
      if (!result.success) return setErrors(result.errors);
      setErrors({});
      props.onSubmit(result.data);
    }
  }

  return (
    <View style={styles.screen}>
      <ScreenHeader spread>
        <Text accessibilityRole="header" style={styles.title}>
          {isCreate ? 'New thought' : 'Edit thought'}
        </Text>
        <Pressable accessibilityRole="button" onPress={onCancel} style={styles.cancel}>
          <Text style={styles.cancelLabel}>Cancel</Text>
        </Pressable>
      </ScreenHeader>

      <ScrollView contentContainerStyle={styles.body} keyboardShouldPersistTaps="handled">
        <Field label="Situation" error={errors.situation}>
          <TextInput
            accessibilityLabel="Situation"
            multiline
            value={situation}
            onChangeText={setSituation}
            placeholder="What was happening?"
            placeholderTextColor={colors.textMuted}
            style={[styles.input, errors.situation ? styles.inputError : null]}
          />
        </Field>

        <Field label="Anxious thought" error={errors.anxiousThought}>
          <TextInput
            accessibilityLabel="Anxious thought"
            multiline
            value={anxiousThought}
            onChangeText={setAnxiousThought}
            placeholder="What went through your mind?"
            placeholderTextColor={colors.textMuted}
            style={[styles.input, errors.anxiousThought ? styles.inputError : null]}
          />
        </Field>

        {isCreate ? (
          <Field label="How strongly do you believe it right now?" error={errors.rating}>
            <RatingPicker value={rating} onChange={setRating} />
          </Field>
        ) : null}

        <Pressable accessibilityRole="button" onPress={handleSave} style={styles.save}>
          <Text style={styles.saveLabel}>Save</Text>
        </Pressable>
      </ScrollView>
    </View>
  );
}

function Field({
  label,
  error,
  children,
}: {
  label: string;
  error?: string;
  children: React.ReactNode;
}) {
  return (
    <View style={styles.field}>
      <Text style={styles.label}>{label}</Text>
      {children}
      {error ? (
        <Text accessibilityRole="alert" style={styles.error}>
          {error}
        </Text>
      ) : null}
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.background },
  title: { ...typography.title, color: colors.text },
  cancel: { minHeight: minTouchTarget, justifyContent: 'center', paddingHorizontal: spacing.sm },
  cancelLabel: { ...typography.body, color: colors.textMuted },
  body: { padding: spacing.md, gap: spacing.lg },
  field: { gap: spacing.sm },
  label: { ...typography.heading, color: colors.text },
  input: {
    ...typography.body,
    minHeight: 96,
    padding: spacing.md,
    textAlignVertical: 'top',
    color: colors.text,
    backgroundColor: colors.surface,
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: 8,
  },
  inputError: { borderColor: colors.danger },
  error: { ...typography.caption, color: colors.danger },
  save: {
    minHeight: minTouchTarget,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 8,
    backgroundColor: colors.primary,
  },
  saveLabel: { ...typography.heading, color: colors.onPrimary },
});

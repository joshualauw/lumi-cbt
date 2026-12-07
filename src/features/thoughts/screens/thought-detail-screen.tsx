import { useLocalSearchParams, useRouter } from 'expo-router';
import { useEffect } from 'react';
import { Alert, Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';

import { useDb } from '@/db/provider';
import { ScreenHeader } from '@/shared/components/screen-header';
import { colors, minTouchTarget, spacing, typography } from '@/theme';

import { formatFullDate } from '../data/format-thought-date';
import { deleteThought } from '../data/thoughts-repository';
import { useThought } from '../hooks/use-thought';

/** One thought in full, with Edit and Delete. */
export function ThoughtDetailScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams<{ id: string }>();
  const thoughtId = Number(id);
  const { db, notifyChanged } = useDb();
  const thought = useThought(thoughtId);

  const goBack = () => (router.canGoBack() ? router.back() : router.replace('/'));

  // Leave when the thought is gone: right after a confirmed delete, or for an unknown id.
  useEffect(() => {
    if (!thought) goBack();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [thought]);

  if (!thought) return null;

  function confirmDelete() {
    Alert.alert('Delete this thought?', 'Its ratings are deleted too. This cannot be undone.', [
      { text: 'Cancel', style: 'cancel' },
      {
        text: 'Delete',
        style: 'destructive',
        onPress: () => {
          deleteThought(db, thoughtId);
          notifyChanged();
        },
      },
    ]);
  }

  return (
    <View style={styles.screen}>
      <ScreenHeader>
        <Pressable accessibilityRole="button" onPress={goBack} style={styles.back}>
          <Text style={styles.backLabel}>Back</Text>
        </Pressable>
        <Text accessibilityRole="header" style={styles.title}>
          Thought
        </Text>
      </ScreenHeader>

      <ScrollView contentContainerStyle={styles.body}>
        <Detail label="Situation" value={thought.situation} />
        <Detail label="Anxious thought" value={thought.anxiousThought} />
        <Detail label="Belief rating" value={`${thought.currentRating} / 10`} />
        <Detail label="Captured" value={formatFullDate(thought.createdAt)} />

        <View style={styles.actions}>
          <Pressable
            accessibilityRole="button"
            onPress={() => router.push(`/thoughts/${thoughtId}/edit`)}
            style={[styles.action, styles.edit]}
          >
            <Text style={styles.editLabel}>Edit</Text>
          </Pressable>
          <Pressable
            accessibilityRole="button"
            onPress={confirmDelete}
            style={[styles.action, styles.delete]}
          >
            <Text style={styles.deleteLabel}>Delete</Text>
          </Pressable>
        </View>
      </ScrollView>
    </View>
  );
}

function Detail({ label, value }: { label: string; value: string }) {
  return (
    <View style={styles.detail}>
      <Text style={styles.label}>{label}</Text>
      <Text style={styles.value}>{value}</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.background },
  back: { minHeight: minTouchTarget, justifyContent: 'center', paddingRight: spacing.sm },
  backLabel: { ...typography.body, color: colors.textMuted },
  title: { ...typography.title, color: colors.text },
  body: { padding: spacing.md, gap: spacing.lg },
  detail: { gap: spacing.xs },
  label: { ...typography.caption, color: colors.textMuted },
  value: { ...typography.body, color: colors.text },
  actions: { flexDirection: 'row', gap: spacing.md },
  action: {
    flex: 1,
    minHeight: minTouchTarget,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: 8,
    borderWidth: 1,
  },
  edit: { backgroundColor: colors.primary, borderColor: colors.primary },
  editLabel: { ...typography.heading, color: colors.onPrimary },
  delete: { backgroundColor: colors.surface, borderColor: colors.danger },
  deleteLabel: { ...typography.heading, color: colors.danger },
});

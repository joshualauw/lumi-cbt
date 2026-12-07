import { Pressable, StyleSheet, Text, View } from 'react-native';

import { colors, minTouchTarget, spacing, typography } from '@/theme';

import { formatShortDate } from '../data/format-thought-date';
import type { ThoughtSummary } from '../data/thoughts-repository';

type ThoughtRowProps = {
  thought: ThoughtSummary;
  onPress: () => void;
};

/** One thought in the list: the anxious thought, its situation, the capture date and the current rating. */
export function ThoughtRow({ thought, onPress }: ThoughtRowProps) {
  return (
    <Pressable
      accessibilityRole="button"
      accessibilityLabel={`${thought.anxiousThought}. ${thought.situation}. Rating ${thought.currentRating}.`}
      onPress={onPress}
      style={({ pressed }) => [styles.row, pressed && styles.pressed]}
    >
      <View style={styles.text}>
        <Text numberOfLines={2} style={styles.thought}>
          {thought.anxiousThought}
        </Text>
        <Text numberOfLines={1} style={styles.situation}>
          {thought.situation}
        </Text>
        <Text style={styles.date}>{formatShortDate(thought.createdAt)}</Text>
      </View>
      <View style={styles.badge}>
        <Text style={styles.badgeLabel}>{thought.currentRating}</Text>
      </View>
    </Pressable>
  );
}

const styles = StyleSheet.create({
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    minHeight: minTouchTarget,
    padding: spacing.md,
    borderRadius: 8,
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.surface,
  },
  pressed: { backgroundColor: colors.primarySoft },
  text: { flex: 1, gap: spacing.xs },
  thought: { ...typography.body, color: colors.text },
  situation: { ...typography.caption, color: colors.textMuted },
  date: { ...typography.caption, color: colors.textMuted },
  badge: {
    minWidth: minTouchTarget,
    minHeight: minTouchTarget,
    alignItems: 'center',
    justifyContent: 'center',
    borderRadius: minTouchTarget / 2,
    backgroundColor: colors.primarySoft,
  },
  badgeLabel: { ...typography.heading, color: colors.primary },
});

import { useRouter } from 'expo-router';
import { FlatList, Pressable, StyleSheet, Text, View } from 'react-native';

import { ScreenHeader } from '@/shared/components/screen-header';
import { colors, minTouchTarget, spacing, typography } from '@/theme';

import { ThoughtRow } from '../components/thought-row';
import { useThoughts } from '../hooks/use-thoughts';

/** The Thoughts area: every saved thought, newest first, with a button to capture a new one. */
export function ThoughtsScreen() {
  const router = useRouter();
  const thoughts = useThoughts();

  return (
    <View style={styles.screen}>
      <ScreenHeader spread>
        <Text accessibilityRole="header" style={styles.title}>
          Thoughts
        </Text>
        <Pressable
          accessibilityRole="button"
          onPress={() => router.push('/thoughts/new')}
          style={styles.newButton}
        >
          <Text style={styles.newButtonLabel}>New thought</Text>
        </Pressable>
      </ScreenHeader>

      <FlatList
        data={thoughts}
        keyExtractor={(thought) => String(thought.id)}
        contentContainerStyle={styles.list}
        ItemSeparatorComponent={Separator}
        renderItem={({ item }) => (
          <ThoughtRow thought={item} onPress={() => router.push(`/thoughts/${item.id}`)} />
        )}
        ListEmptyComponent={
          <Text style={styles.empty}>
            No thoughts yet. When one comes up, tap New thought and write it down.
          </Text>
        }
      />
    </View>
  );
}

function Separator() {
  return <View style={styles.separator} />;
}

const styles = StyleSheet.create({
  screen: { flex: 1, backgroundColor: colors.background },
  title: { ...typography.title, color: colors.text },
  newButton: {
    minHeight: minTouchTarget,
    justifyContent: 'center',
    paddingHorizontal: spacing.md,
    borderRadius: 8,
    backgroundColor: colors.primary,
  },
  newButtonLabel: { ...typography.body, color: colors.onPrimary },
  list: { padding: spacing.md },
  separator: { height: spacing.sm },
  empty: {
    ...typography.body,
    color: colors.textMuted,
    textAlign: 'center',
    marginTop: spacing.xl,
  },
});

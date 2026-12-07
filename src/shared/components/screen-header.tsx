import type { ReactNode } from 'react';
import { StyleSheet, View } from 'react-native';
import { useSafeAreaInsets } from 'react-native-safe-area-context';

import { spacing } from '@/theme';

type ScreenHeaderProps = {
  children: ReactNode;
  /** Push the first and last child to opposite edges (title left, action right). */
  spread?: boolean;
};

/** Top row of a screen. Leaves room for the status bar and notch, then a comfortable gap. */
export function ScreenHeader({ children, spread = false }: ScreenHeaderProps) {
  const { top } = useSafeAreaInsets();

  return (
    <View style={[styles.header, { paddingTop: top + spacing.md }, spread && styles.spread]}>
      {children}
    </View>
  );
}

const styles = StyleSheet.create({
  header: {
    flexDirection: 'row',
    alignItems: 'center',
    gap: spacing.md,
    paddingHorizontal: spacing.md,
    paddingBottom: spacing.sm,
  },
  spread: { justifyContent: 'space-between' },
});

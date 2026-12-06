import { StyleSheet, Text, View } from 'react-native';

import { colors, typography } from '@/theme';

// Placeholder until thought capture is built; shows only the area name.
export function ThoughtsScreen() {
  return (
    <View style={styles.container}>
      <Text style={[typography.title, styles.title]}>Thoughts</Text>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    backgroundColor: colors.background,
  },
  title: { color: colors.text },
});

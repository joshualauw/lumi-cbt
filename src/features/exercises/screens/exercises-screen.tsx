import { StyleSheet, Text, View } from 'react-native';

import { colors, typography } from '@/theme';

// Placeholder until exercises are built; shows only the area name.
export function ExercisesScreen() {
  return (
    <View style={styles.container}>
      <Text style={[typography.title, styles.title]}>Exercises</Text>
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

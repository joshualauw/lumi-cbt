import Slider from '@react-native-community/slider';
import { StyleSheet, Text, View } from 'react-native';

import { colors, minTouchTarget, spacing, typography } from '@/theme';

export const RATING_MIN = 0;
export const RATING_MAX = 10;
/** Where the slider starts, so a rating is always set. */
export const RATING_DEFAULT = 5;

type RatingPickerProps = {
  value: number;
  onChange: (rating: number) => void;
};

/** A 0 to 10 slider for how strongly the user believes the thought, with the number shown large. */
export function RatingPicker({ value, onChange }: RatingPickerProps) {
  return (
    <View style={styles.container}>
      {/* The slider announces its own value to screen readers, so the readout is visual only. */}
      <Text accessible={false} style={styles.readout}>
        {value}
      </Text>
      <Slider
        accessibilityLabel="Belief rating"
        minimumValue={RATING_MIN}
        maximumValue={RATING_MAX}
        step={1}
        value={value}
        onValueChange={onChange}
        minimumTrackTintColor={colors.primary}
        maximumTrackTintColor={colors.border}
        thumbTintColor={colors.primary}
        style={styles.slider}
      />
      <View style={styles.ends}>
        <Text style={styles.endLabel}>0 = not at all</Text>
        <Text style={styles.endLabel}>10 = completely</Text>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: { gap: spacing.sm },
  readout: { ...typography.title, textAlign: 'center', color: colors.primary },
  slider: { height: minTouchTarget, width: '100%' },
  ends: { flexDirection: 'row', justifyContent: 'space-between' },
  endLabel: { ...typography.caption, color: colors.textMuted },
});

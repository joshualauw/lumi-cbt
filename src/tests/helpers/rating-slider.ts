import { fireEvent, screen } from '@testing-library/react-native';

/** The belief rating slider on the current screen. */
export const ratingSlider = () => screen.getByLabelText('Belief rating');

/** Moves the slider to a value, as a native slider reports it to JavaScript. */
export async function moveRatingSlider(value: number) {
  await fireEvent(ratingSlider(), 'change', { nativeEvent: { value } });
}

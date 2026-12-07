import { render, screen } from '@testing-library/react-native';

import { RATING_DEFAULT, RatingPicker } from '@/features/thoughts/components/rating-picker';
import { moveRatingSlider, ratingSlider } from '@/tests/helpers/rating-slider';

describe('rating picker', () => {
  it('TC-006: the slider moves in whole numbers from 0 to 10', async () => {
    await render(<RatingPicker value={RATING_DEFAULT} onChange={jest.fn()} />);

    expect(ratingSlider()).toHaveProp('minimumValue', 0);
    expect(ratingSlider()).toHaveProp('maximumValue', 10);
    expect(ratingSlider()).toHaveProp('step', 1);
  });

  it('TC-015: the default is 5', () => {
    expect(RATING_DEFAULT).toBe(5);
  });

  it('shows the value it holds on the slider and as a large number', async () => {
    await render(<RatingPicker value={7} onChange={jest.fn()} />);

    expect(ratingSlider()).toHaveProp('value', 7);
    expect(screen.getByText('7')).toBeOnTheScreen();
  });

  it('labels both ends of the scale', async () => {
    await render(<RatingPicker value={5} onChange={jest.fn()} />);

    expect(screen.getByText('0 = not at all')).toBeOnTheScreen();
    expect(screen.getByText('10 = completely')).toBeOnTheScreen();
  });

  it('reports the new value when the slider moves', async () => {
    const onChange = jest.fn();
    await render(<RatingPicker value={5} onChange={onChange} />);

    await moveRatingSlider(8);

    expect(onChange).toHaveBeenCalledWith(8);
  });

  it('follows the value it is given', async () => {
    const { rerender } = await render(<RatingPicker value={5} onChange={jest.fn()} />);

    await rerender(<RatingPicker value={9} onChange={jest.fn()} />);

    expect(screen.getByText('9')).toBeOnTheScreen();
    expect(screen.queryByText('5')).not.toBeOnTheScreen();
  });
});

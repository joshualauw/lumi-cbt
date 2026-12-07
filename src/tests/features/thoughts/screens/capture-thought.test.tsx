import { screen } from 'expo-router/testing-library';
import { Text } from 'react-native';

import NewThoughtRoute from '@/app/thoughts/new';
import { listThoughts } from '@/features/thoughts/data/thoughts-repository';
import { newUser, renderWithDb } from '@/tests/helpers/render-with-db';
import { moveRatingSlider, ratingSlider } from '@/tests/helpers/rating-slider';

// A stand-in for the Thoughts list: this file only checks where the user lands.
function ListStub() {
  return <Text>list</Text>;
}

const routes = { index: ListStub, 'thoughts/new': NewThoughtRoute };

const situationInput = () => screen.getByLabelText('Situation');
const thoughtInput = () => screen.getByLabelText('Anxious thought');
const save = () => screen.getByRole('button', { name: 'Save' });

async function openCapture() {
  return renderWithDb(routes, { initialUrl: '/thoughts/new' });
}

describe('capture a thought', () => {
  it('opens the capture form at /thoughts/new', async () => {
    await openCapture();

    expect(screen).toHavePathname('/thoughts/new');
    expect(screen.getByRole('header', { name: 'New thought' })).toBeOnTheScreen();
  });

  it('TC-001: saving a complete thought stores it with its rating and returns to the list', async () => {
    const { db } = await openCapture();
    const user = newUser();

    await user.type(situationInput(), 'Before the maths exam');
    await user.type(thoughtInput(), "I'll fail");
    await moveRatingSlider(8);
    await user.press(save());

    const saved = listThoughts(db);
    expect(saved).toHaveLength(1);
    expect(saved[0]).toMatchObject({
      situation: 'Before the maths exam',
      anxiousThought: "I'll fail",
      currentRating: 8,
    });
    expect(screen).toHavePathname('/');
  });

  it('TC-002: a missing situation shows an error and saves nothing', async () => {
    const { db } = await openCapture();
    const user = newUser();

    await user.type(thoughtInput(), "I'll fail");
    await user.press(save());

    expect(screen.getByText('Describe the situation')).toBeOnTheScreen();
    expect(listThoughts(db)).toHaveLength(0);
    expect(screen).toHavePathname('/thoughts/new');
  });

  it('TC-003: a missing anxious thought shows an error and saves nothing', async () => {
    const { db } = await openCapture();
    const user = newUser();

    await user.type(situationInput(), 'Before the maths exam');
    await user.press(save());

    expect(screen.getByText('Write the thought')).toBeOnTheScreen();
    expect(listThoughts(db)).toHaveLength(0);
  });

  it('TC-005: a field with only spaces counts as empty', async () => {
    const { db } = await openCapture();
    const user = newUser();

    await user.type(situationInput(), '    ');
    await user.type(thoughtInput(), "I'll fail");
    await user.press(save());

    expect(screen.getByText('Describe the situation')).toBeOnTheScreen();
    expect(listThoughts(db)).toHaveLength(0);
  });

  it('TC-006: the rating slider moves in whole numbers from 0 to 10', async () => {
    await openCapture();

    expect(ratingSlider()).toHaveProp('minimumValue', 0);
    expect(ratingSlider()).toHaveProp('maximumValue', 10);
    expect(ratingSlider()).toHaveProp('step', 1);
  });

  it('TC-007: leaving without saving stores nothing', async () => {
    const { db } = await openCapture();
    const user = newUser();

    await user.type(situationInput(), 'Before the maths exam');
    await moveRatingSlider(2);
    await user.press(screen.getByRole('button', { name: 'Cancel' }));

    expect(listThoughts(db)).toHaveLength(0);
    expect(screen).toHavePathname('/');
  });

  it('TC-015: saving without touching the slider stores a rating of 5', async () => {
    const { db } = await openCapture();
    const user = newUser();

    expect(ratingSlider()).toHaveProp('value', 5);
    expect(screen.getByText('5')).toBeOnTheScreen();

    await user.type(situationInput(), 'Before the maths exam');
    await user.type(thoughtInput(), "I'll fail");
    await user.press(save());

    const saved = listThoughts(db);
    expect(saved).toHaveLength(1);
    expect(saved[0].currentRating).toBe(5);
  });

  it('shows the number the slider is on', async () => {
    await openCapture();

    await moveRatingSlider(9);

    expect(screen.getByText('9')).toBeOnTheScreen();
    expect(ratingSlider()).toHaveProp('value', 9);
  });
});

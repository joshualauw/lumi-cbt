import { screen } from 'expo-router/testing-library';
import { Text } from 'react-native';

import EditThoughtRoute from '@/app/thoughts/[id]/edit';
import { createTestDb } from '@/tests/helpers/test-db';
import { createThought, getThought } from '@/features/thoughts/data/thoughts-repository';
import { newUser, renderWithDb } from '@/tests/helpers/render-with-db';

function ListStub() {
  return <Text>list</Text>;
}

const routes = { index: ListStub, 'thoughts/[id]/edit': EditThoughtRoute };

const situationInput = () => screen.getByLabelText('Situation');
const thoughtInput = () => screen.getByLabelText('Anxious thought');
const save = () => screen.getByRole('button', { name: 'Save' });

async function openEdit() {
  const db = createTestDb();
  const id = createThought(db, {
    situation: 'Before the maths exam',
    anxiousThought: "I'll fail",
    rating: 8,
  });
  await renderWithDb(routes, { db, initialUrl: `/thoughts/${id}/edit` });
  return { db, id };
}

describe('edit a thought', () => {
  it('opens the edit form at /thoughts/[id]/edit with the saved text filled in', async () => {
    const { id } = await openEdit();

    expect(screen).toHavePathname(`/thoughts/${id}/edit`);
    expect(screen.getByRole('header', { name: 'Edit thought' })).toBeOnTheScreen();
    expect(situationInput()).toHaveDisplayValue('Before the maths exam');
    expect(thoughtInput()).toHaveDisplayValue("I'll fail");
  });

  it('TC-008: saving new text keeps the same rating', async () => {
    const { db, id } = await openEdit();
    const user = newUser();

    await user.clear(thoughtInput());
    await user.type(thoughtInput(), 'I might struggle');
    await user.press(save());

    expect(getThought(db, id)).toMatchObject({
      situation: 'Before the maths exam',
      anxiousThought: 'I might struggle',
      currentRating: 8,
    });
    expect(screen).toHavePathname('/');
  });

  it('TC-009: clearing a field shows an error and keeps the old text', async () => {
    const { db, id } = await openEdit();
    const user = newUser();

    await user.clear(situationInput());
    await user.press(save());

    expect(screen.getByText('Describe the situation')).toBeOnTheScreen();
    expect(getThought(db, id)?.situation).toBe('Before the maths exam');
    expect(screen).toHavePathname(`/thoughts/${id}/edit`);
  });

  it('TC-010: the edit form shows no rating slider', async () => {
    await openEdit();

    // The two text fields are there, so the form did render; only the rating is missing.
    expect(situationInput()).toBeOnTheScreen();
    expect(screen.queryByLabelText('Belief rating')).not.toBeOnTheScreen();
    expect(screen.queryByText('How strongly do you believe it right now?')).not.toBeOnTheScreen();
  });

  it('TC-011: leaving without saving keeps the old text', async () => {
    const { db, id } = await openEdit();
    const user = newUser();

    await user.clear(thoughtInput());
    await user.type(thoughtInput(), 'something else');
    await user.press(screen.getByRole('button', { name: 'Cancel' }));

    expect(getThought(db, id)?.anxiousThought).toBe("I'll fail");
    expect(screen).toHavePathname('/');
  });
});

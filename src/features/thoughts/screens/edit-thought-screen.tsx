import { useLocalSearchParams, useRouter } from 'expo-router';

import { useDb } from '@/db/provider';

import { ThoughtForm } from '../components/thought-form';
import { updateThoughtText } from '../data/thoughts-repository';
import { useThought } from '../hooks/use-thought';

/** Edit form for a thought's two text fields. The rating is never shown or changed here. */
export function EditThoughtScreen() {
  const router = useRouter();
  const { id } = useLocalSearchParams<{ id: string }>();
  const thoughtId = Number(id);
  const { db, notifyChanged } = useDb();
  const thought = useThought(thoughtId);

  if (!thought) return null;

  const goBack = () => (router.canGoBack() ? router.back() : router.replace('/'));

  return (
    <ThoughtForm
      mode="edit"
      initial={{ situation: thought.situation, anxiousThought: thought.anxiousThought }}
      onCancel={goBack}
      onSubmit={(values) => {
        updateThoughtText(db, thoughtId, values);
        notifyChanged();
        goBack();
      }}
    />
  );
}

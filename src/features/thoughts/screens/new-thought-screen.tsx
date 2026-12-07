import { useRouter } from 'expo-router';

import { useDb } from '@/db/provider';

import { ThoughtForm } from '../components/thought-form';
import { createThought } from '../data/thoughts-repository';

/** Capture form. Saving returns to the Thoughts list; cancelling saves nothing. */
export function NewThoughtScreen() {
  const router = useRouter();
  const { db, notifyChanged } = useDb();

  return (
    <ThoughtForm
      mode="create"
      onCancel={() => (router.canGoBack() ? router.back() : router.replace('/'))}
      onSubmit={(values) => {
        createThought(db, values);
        notifyChanged();
        router.replace('/');
      }}
    />
  );
}

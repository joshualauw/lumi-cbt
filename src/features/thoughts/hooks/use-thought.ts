import { useMemo } from 'react';

import { useDb } from '@/db/provider';

import { getThought } from '../data/thoughts-repository';

/** One thought by id, or undefined if it does not exist. Re-reads after any data change. */
export function useThought(id: number) {
  const { db, version } = useDb();

  // `version` is not used inside, but a change to it means the data may have changed.
  // eslint-disable-next-line react-hooks/exhaustive-deps
  return useMemo(() => getThought(db, id), [db, id, version]);
}

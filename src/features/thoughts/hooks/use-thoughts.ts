import { useMemo } from 'react';

import { useDb } from '@/db/provider';

import { listThoughts } from '../data/thoughts-repository';

/** Every thought, newest first. Re-reads after any data change. */
export function useThoughts() {
  const { db, version } = useDb();

  // `version` is not used inside, but a change to it means the data may have changed.
  // eslint-disable-next-line react-hooks/exhaustive-deps
  return useMemo(() => listThoughts(db), [db, version]);
}

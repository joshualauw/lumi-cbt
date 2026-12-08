---
status: done
depends_on: []
---

# Design

## Context

`belief_ratings` already holds one row per rating (`thought_id`, `value` with a 0 to 10 check, `created_at`), with an index on (`thought_id`, `created_at`) and cascade delete. `ThoughtsDao.createThought` writes the first row; `ThoughtSummary.currentRating` reads the latest row through a subquery. Nothing adds a later rating or reads the whole history. Behavior is in the `rescore` and `thought-detail` specs.

## Goals / Non-Goals

**Goals:**
- Add a rating to a thought, stamped with the real moment.
- Watch a thought's ratings, newest first.

**Non-Goals:**
- No migration and no new table.
- No editing or deleting single ratings.

## Decisions

- **`addRating({thoughtId, value, now})`** on `ThoughtsDao` inserts one `belief_ratings` row with `created_at` = `now` (default the current time) and returns nothing. It does not touch the thought row, so `updated_at` and `happened_at` stay as they were; rescoring is not editing.
- **`watchRatings(thoughtId)`** returns `Stream<List<BeliefRating>>` (Drift's generated row class), ordered by `created_at` then `id`, both descending, the same tie-break the current-rating subquery uses, so the first item always equals `currentRating`. Alternative: a new summary class; rejected because the generated row already has exactly the fields shown.
- **Provider.** `ratingHistoryProvider` is a `StreamProvider.family<List<BeliefRating>, int>` beside the other thought providers.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [Two ratings in the same millisecond] → ordered by id as well, so the newest insert is first.
- [The database check rejects a value outside 0 to 10] → the dialog only offers 0 to 10; a test still covers the rejection.

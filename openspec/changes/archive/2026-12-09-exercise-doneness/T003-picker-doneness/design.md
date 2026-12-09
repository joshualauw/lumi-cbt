---
status: done
depends_on: [T001]
---

# Design

## Context

The picker ([exercise_pick_screen.dart](lib/features/exercises/screens/exercise_pick_screen.dart)) gets a `Set<int>` of thought ids from `exerciseDoneIdsProvider`, which wraps `ExerciseRecordsDao.watchDoneThoughtIds`. It shows an outlined check and the word "Done" for those thoughts, and `orderForPicker` puts them last. T001 provides `Doneness` and `ExerciseInfo.parts.evaluate`. See proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- The picker shows `[icon] m/n done` under a thought that has a record, and orders by fully done.
- A provider hands out each thought's full `Doneness` for an exercise, so later screens can use the per-part states.

**Non-Goals:**
- The picker never shows part names or states; it reads `done`, `total` and `isComplete` only.
- No other screen changes (thought detail, Exercises list, saved sheet).
- No storage of doneness.

## Decisions

- **DAO returns answers, not ids.** Replace `watchDoneThoughtIds(exercise)` with `watchAnswersByThought(exercise)`, a `Stream<Map<int, String>>` of thought id to saved answers text. Rationale: doneness is computed in Dart from the typed answers, so the DAO stays a plain query layer (queries live in DAOs, ARCHITECTURE.md). Alternative: a stored `doneCount` column; rejected, it needs a migration and goes stale when parts change.
- **`exerciseByKey(String key)`** added to `exercise_catalog.dart`, returning the catalog's `ExerciseInfo` or null. The provider uses it to find the exercise's parts from the key stored on the record.
- **`exerciseDonenessProvider`** replaces `exerciseDoneIdsProvider`: a `StreamProvider.family<Map<int, Doneness>, String>` keyed by exercise key. It maps each saved answers text through `parts.evaluate`. An unknown key yields an empty map. A thought with no record is absent from the map, which is how "no record" differs from `0/n` (ED-011).
- **Order**: `orderForPicker(thoughts, Map<int, Doneness>)` puts thoughts whose doneness is missing or not `isComplete` first, then complete ones, each group keeping the incoming newest-first order (ET-005, ET-022).
- **Option label**: `Icon(complete ? Icons.check_circle : Icons.check_circle_outline, size: 16)` and the text `${done}/${total} done`, in the same row, color and spacing as today's mark. The Done constant `doneMark` is removed. The option's screen-reader label ends with `${done} of ${total} done` and no part name (ED-031).
- **No deviation from ARCHITECTURE.md.** GLOSSARY.md gets "Doneness" at archive, noted in the proposal Impact.

## Risks / Trade-offs

- [The picker re-evaluates every record of the exercise on each database change] → A single user has at most a few hundred thoughts and the parse is trivial; no caching.
- [A stale unknown exercise key in the database] → The provider returns an empty map for it, so the picker shows no labels instead of crashing.
- [The 0/n label on an accidentally empty save looks odd] → It is the specified behavior; deleting the record clears it.

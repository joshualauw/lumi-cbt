---
status: done
depends_on: []
---

# Design

## Context

`ExerciseRecordsDao` can watch one exercise's answers by thought (`watchAnswersByThought`) or one record (`watchRecord`), but nothing returns all the records of one thought. `exerciseByKey` and `ExerciseInfo.parts.evaluate` already turn a stored key and answers text into a `Doneness`. See proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- A stream of a thought's records, and a provider that gives, for that thought, each exercise that has a record with its `Doneness`, in catalog order.

**Non-Goals:**
- No screen (T002), no schema change, no stored doneness.
- No change to the picker's provider.

## Decisions

- **DAO**: add `watchRecordsForThought(int thoughtId)` returning `Stream<Map<String, String>>`, exercise key to answers text. Rationale: same shape as `watchAnswersByThought`, one query, and the DAO stays a plain query layer (ARCHITECTURE.md: queries live in DAOs).
- **Provider**: add `thoughtExercisesProvider`, a `StreamProvider.family<List<ThoughtExercise>, int>` keyed by thought id, in `exercise_providers.dart`. `ThoughtExercise` pairs an `ExerciseInfo` with its `Doneness`. It walks `exerciseCatalog` and keeps the entries whose key is in the map, so the order is the catalog's and an unknown stored key is ignored. Alternative: sort by most recent update; rejected for stability and because the catalog order is what the rest of the app uses.
- **`ThoughtExercise`** is a small immutable class next to the provider (or in `logic/`), not a record type, so tests and widgets can name it.
- **No deviation from ARCHITECTURE.md.** GLOSSARY.md is unchanged.

## Risks / Trade-offs

- [The detail re-evaluates all of a thought's records on every change to them] → At most four records per thought; trivial.
- [A record for an exercise that was later removed from the catalog] → It is ignored, so it neither crashes nor shows.

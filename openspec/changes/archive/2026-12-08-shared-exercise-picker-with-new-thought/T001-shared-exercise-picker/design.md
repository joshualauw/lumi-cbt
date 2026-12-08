---
status: done
depends_on: []
---

# Design

## Context

`DetectivePickScreen` hardcodes Detective in five places: the `detectiveDoneMark` string (also in its accessibility label), the push to `/exercises/detective/thought/$id`, `detectiveDoneIdsProvider`, the app-bar title, and the class and route (`/exercises/detective/pick`). The catalog's `ExerciseInfo` already has a `pickRoute`, and `ExerciseRecordsDao.watchDoneThoughtIds(exercise)` already takes the exercise key. `thoughtsProvider` already returns thoughts newest first. Behavior is in the `exercise-thought-picker` spec; motivation is in `proposal.md`.

## Goals / Non-Goals

**Goals:**
- One `ExercisePickScreen` for every exercise, with Detective moved onto it.
- The "Done" mark and the not-done-first order (ET-001 to ET-007).

**Non-Goals:**
- No creating a thought in the picker, and no change to the intro page (T002).
- No change to the Detective form or its routes.

## Decisions

- **The catalog drives it.** `ExerciseInfo` gains `formRoute`, a function from a thought id to the exercise form's path (a top-level function tear-off keeps the catalog `const`; for Detective `'/exercises/detective/thought/$id'`). The screen takes an `ExerciseInfo` and reads the title (`exercise.name`), the done-set key (`exercise.key`) and the destination (`exercise.formRoute(id)`). Alternative: a path template with `:thoughtId` replaced by the id; rejected as string surgery on something that is already a function.
- **Done set.** `detectiveDoneIdsProvider` is replaced by `exerciseDoneIdsProvider`, a `StreamProvider.family<Set<int>, String>` over `watchDoneThoughtIds(key)`. Nothing else in the database layer changes.
- **Mark.** `const String doneMark = 'Done'` replaces `detectiveDoneMark`, in both the visible mark and the option's `Semantics` label. The screen already says which exercise it is, so the word carries no name.
- **Order.** A pure function `orderForPicker(thoughts, doneIds)` in `lib/features/exercises/logic/picker_order.dart` returns the not-done thoughts then the done ones, each keeping the incoming order. Because `thoughtsProvider` is already newest first (created time, then id), a stable split gives newest first inside each group with no sorting of its own. Done and not-done are never mixed by date (ET-005).
- **Reordering** happens by itself: the done set is a stream, so a thought moves down the next time the dropdown is built after its record is saved (ET-007).
- **Prompt text** becomes "Which thought do you want to work on?" instead of "investigate", since the screen is no longer about one exercise.
- **Routes.** The router builds one pick route per catalog entry from `exercise.pickRoute`, each with an `ExercisePickScreen(exercise: ...)`. `/exercises/detective/pick` keeps its path, so the Detective form's delete (`popOrGo(context, '/exercises/detective/pick')`) and every existing deep path keep working. The intro route stays explicit for now.
- **Files.** `detective_pick_screen.dart` is replaced by `exercise_pick_screen.dart`, and the old test file by `exercise_pick_test.dart`, run through Detective's catalog entry.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [Changing the title and mark text breaks tests that look for "Detective done"] → they are updated in this ticket (`detective_delete_test.dart` uses the mark) and the full suite is the check.
- [A function field in a `const` catalog entry only works with a top-level function] → use a private top-level function for Detective; a later exercise adds its own.
- [The dropdown keeps its internal selected index after returning from the form] → the existing controller-clear on return stays; the order change makes it more visible, so a test covers choosing the same thought twice.
- [Moving the done thoughts below could surprise the user mid-scroll] → the list only changes when the picker is rebuilt, after the user returns from a form.

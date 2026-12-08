---
status: done
depends_on: [T001, T002]
---

# Design

## Context

See proposal.md and the `control-check-exercise` spec. Detective is the model: `ExerciseInfo` entries in `exercise_catalog.dart` feed the Exercises list, the intro and the picker; `router.dart` still wires Detective's intro and form routes by hand (only the picker route comes from the catalog loop); `DetectiveFormScreen` loads the thought and its record, guards loading and errors, saves through `ExerciseRecordsDao.saveRecord` under an `ExerciseKeys` key, and deletes its record. Records are JSON text in the existing `exercise_records` table, one per thought and exercise, so no schema change is needed.

## Goals / Non-Goals

**Goals:**
- Control check as one catalog entry plus its own answers and form; nothing is copied from Detective's screen except what is shared first.
- A future exercise costs one catalog entry, one answers file and one form.

**Non-Goals:**
- Next and previous exercise buttons.
- A generic form engine; each exercise keeps its own form.

## Decisions

- **Catalog carries the routes**: `ExerciseInfo` gets a `slug` (`detective`, `control-check`), derived `introRoute`, `pickRoute` and `formPath` (`/exercises/<slug>/thought/:thoughtId`) getters, `formRoute(id)` as a method, and a `formBuilder` (`Widget Function(int thoughtId)`) that the router uses. The router then registers intro, picker and form routes from `exerciseCatalog` in one loop and drops the hand-written Detective routes. Existing paths stay identical, so `/exercises/detective/pick` and the like keep working. Alternative: add a second set of hand-written routes; rejected, it is the duplication to avoid.
- **Order**: `exerciseCatalog = [controlCheckExercise, detectiveExercise]`, the glossary order (EL-013).
- **Shared form shell**: a small `ExerciseFormLoader` in `lib/features/exercises/widgets/` takes the thought id, the exercise's display name and a record provider, handles the thought-gone redirect to Exercises, the loading and error scaffolds and "no thought", and builds the exercise's form once from the thought and the saved record (`null` when none), so typing is not reset by later updates. A `confirmAndDeleteExerciseRecord` helper next to it holds the delete flow (confirm, delete only this record, go to the picker). Detective is moved onto both first, with its existing tests as the guard, then Control check uses them.
- **Answers**: `ControlCheckAnswers` with a nullable `ControlLevel` (`inControl`, `partly`, `outside`, stored by name and never renamed), `reason` and `letGo`, JSON in and out the way `DetectiveAnswers` does (malformed data opens as a blank form). `validateControlCheck` requires a choice ("Choose one"), trims both texts, and returns `letGo` empty when the choice is In my control. The key is `ExerciseKeys.controlCheck = 'control_check'`.
- **Hidden let-go text is dropped on save**, not kept: what the user cannot see is not kept. If they switch back to Partly before saving, the text they typed is still in the field and comes back.
- **Choice widget**: `ChoiceBoxes<ControlLevel>` from T002 with the labels In my control, Partly and Outside my control. A `controlCheckRecordProvider` mirrors the Detective one.
- **Saved sheet**: the form calls `showExerciseSavedSheet` from T001 with the message "Now that you have thought about what is in your control, how strongly do you believe this thought?".
- **Icon and texts**: `Icons.tune` for the card; the about text and the three parts are plain strings in the catalog entry (what the exercise is; whether it is in your control; why; what could help you let go). They are provisional wording.
- **Deviation from ARCHITECTURE.md**: none. No new library; the shared widgets follow the "used by 2+ features" rule.

## Risks / Trade-offs

- [Moving Detective onto the shell breaks it] → do that first in its own task group, with the Detective tests (DE codes) unchanged as the guard.
- [Import cycle: catalog imports form screens, form screens import the catalog] → form screens never import the catalog; they get their exercise name and message as constants.
- [The router change breaks a deep link or a test that pushes a route] → paths are unchanged; exercise tests that navigate by `pickRoute` and `formRoute` keep working through the getters.
- [Let-go text lost when the user flips the choice back and forth] → the field keeps its text while the form is open; only what is saved is dropped.

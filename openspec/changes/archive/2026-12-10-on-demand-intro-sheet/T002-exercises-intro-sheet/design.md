---
status: done
depends_on: [T001]
---

# Design

## Context

`ExercisesScreen` builds an `ExerciseCard` per catalog entry with `onTap: () => context.push(exercise.introRoute)`. `ExerciseInfo` derives its other routes from `introRoute` (`/exercises/$slug`): `pickRoute` is `$introRoute/pick`, `formPath` is `$introRoute/thought/:thoughtId`. The router has a route for `introRoute` building `ExerciseIntroScreen`. The picker (`ExercisePickScreen`) has `AppBar(title: Text(exercise.name))`, and each of the four forms has an app bar with its name and, when a record is saved, a `DeleteIconButton` in `actions`. See proposal.md and the specs `intro-sheet`, `exercise-list` and `exercise-doneness`.

## Goals / Non-Goals

**Goals:**
- A card opens the picker. The info icon, on the picker and on every form, opens the sheet.
- The intro screen and its route are gone.

**Non-Goals:**
- No change to the picker, the forms or the exercise catalog's content (name, icon, about, parts).

## Decisions

- **`introRoute` becomes `basePath`** (`/exercises/$slug`), still the prefix of `pickRoute` and `formPath`. Only the intro route registration goes, so every existing pick and form URL is unchanged. `ExerciseIntroScreen` and its router entry are deleted.
- **The card taps `context.push(exercise.pickRoute)`** (EL-003, EL-014, EL-019, EL-024, EL-028, EL-029). Back from the picker returns to the list; with no saved thoughts the picker already shows the new-thought form (existing behavior), so EL-028 needs no new logic.
- **`ExerciseInfoButton(exercise)`** in `lib/features/exercises/widgets/` returns an `InfoIconButton` with the tooltip "About ${exercise.name}" whose press calls `showIntroSheet` with the catalog's name, icon, about, "You will write down", and `exercise.parts.labels`, numbered (IS-013 to IS-015). The sheet's lines come from the same `parts` the doneness uses, so ED-005 holds by construction.
- **Placement** (IS-001 to IS-003, IS-006): `AppBar(actions: [ExerciseInfoButton(exercise), ...])` on the picker, in front of nothing else; on each form the button goes first in `actions`, so it sits left of the `DeleteIconButton`. The new-thought mode and the no-thoughts case share the picker's app bar, so they keep it.
- **Tests** that tap through the intro now tap the card and land on the picker; `exercise_intro_test.dart` becomes sheet tests, and `detective_journey_test.dart` loses its Start step.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [A deep link or a saved route to the intro would now 404] → The app has no links to it and routes are not persisted (it opens on Thoughts every time), so nothing refers to it.
- [Four forms and the picker each need the button] → One small widget keeps each change to one line in `actions`.

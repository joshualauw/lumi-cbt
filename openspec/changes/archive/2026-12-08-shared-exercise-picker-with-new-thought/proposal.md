# Proposal

## Why

The thought picker is built for Detective only: its title, its "Detective done" mark, its done-set and its destination are all hardcoded, so the next exercise would start from a copy of the whole screen. The picker also wastes most of its screen and has no way to start from a thought you have not captured yet, which sends a user with no thoughts on a detour through the capture form. This change makes one picker that every exercise reuses, orders it so unfinished work comes first, and lets a thought be created right there.

## What Changes

- One shared exercise picker replaces the Detective-only one. Its title is the exercise's name, and it opens that exercise's form for the chosen thought. Detective moves onto it, and the next exercise only adds a catalog entry.
- The mark on a thought that already has the exercise is the plain word "Done", not "Detective done", including in its accessibility label.
- The dropdown has two groups: thoughts not yet done first, newest first, then done thoughts, newest first. A newer thought that is already done sits below an older one that is not.
- Below the dropdown, a "Create new thought" button reveals the capture form in place (situation, anxious thought, belief rating slider, a wide Save button, the same rules as capture). The dropdown stays visible and the button reads "Cancel" while the form is open.
- Saving there creates the thought exactly as capture does and immediately opens the exercise's form for it. Back returns to the picker, where the form is hidden again and the new thought is listed as not done.
- With no saved thoughts the picker shows the form already open and no dropdown. The exercise intro page no longer shows the "capture a thought first" message or its capture button, so Start always works.
- The capture form's fields, rating and Save button become a reusable body widget used by the capture screen, the edit screen and the picker, with their behavior unchanged.

## Capabilities

### New Capabilities
- `exercise-thought-picker`: how the user chooses, or creates, the thought an exercise runs on: the dropdown and its order, the "Done" mark, creating a thought in place, and the empty case. It applies to every exercise.

### Modified Capabilities
- `detective-exercise`: the "User picks a thought for Detective" requirement (DE-001 to DE-004) is removed; the shared capability now owns it.
- `exercise-list`: the intro page always shows Start, and the "invites a first capture" requirement (EL-007 to EL-009) is removed.
- `thought-capture`: a thought can also be created from an exercise's picker, under the same rules and with the same first belief rating.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | shared-exercise-picker | — | One picker for every exercise: catalog form route, generic done-set, "Done" mark, not-done-first order, Detective moved onto it |
| T002 | create-thought-in-picker | T001 | Reusable thought form body, "Create new thought" in the picker, the empty-state form, and Start always working on the intro |

## Impact

- **Users and features** (from `GLOSSARY.md`): Me; Exercises (every exercise's thought picker); Thought capture (a second place to create a thought).
- **Code**: `lib/features/exercises/` (picker screen, catalog, providers, a small ordering helper, intro screen), `lib/features/thoughts/widgets/` (form body extracted from `ThoughtForm`), `lib/app/router.dart`, and the matching tests under `test/`.
- **Dependencies**: none new.
- **GLOSSARY.md**: no update needed. "Done" is an interface word, not a domain term.
- **ARCHITECTURE.md**: no update needed. The picker stays in `features/exercises`; the form body stays in `features/thoughts/widgets`, where the exercises feature already imports the thoughts providers.

### Out of scope

- Rescore, and any other exercise.
- Changing the capture screen's own behavior (it still saves and returns to Thoughts).
- Changing the Detective form, its delete, or its bottom sheet.
- Sorting by anything other than "done or not, then newest first".

### Assumptions

- Within the done group, thoughts are ordered by when they were captured, newest first, like the other group.
- A thought created in the picker follows exactly the capture rules, including the required rating (TC-002, TC-003, TC-005, TC-016).
- Cancel hides the form and discards what was typed.
- With no thoughts there is nothing to choose, so the dropdown is not shown and the form has no Cancel button.
- The picker's prompt is generic ("Which thought do you want to work on?") since it is no longer about investigating.
- The exercise form opens with a push, so Back from it returns to the picker.

# Proposal

## Why

Thoughts can be captured but nothing can be done with them yet; the Exercises area is an empty placeholder. Detective is the first exercise: it is borrowed from the book's Detective worksheet and has one sitting and three plain parts, so it is the smallest real exercise. It also fixes the shape every later exercise reuses: one living record per thought and exercise, edited in place, with no history.

## What Changes

- The Exercises area lists exercises as cards under a title bar, like Thoughts. Detective is the only card, with a magnifying-glass icon, its name and a one-line description.
- Tapping the Detective card opens an intro page that says what Detective is and has a Start button. With no saved thoughts, the page shows a message and a button to capture a thought instead of Start.
- Start opens a thought picker (a dropdown, latest thought first, marking thoughts that already have a Detective). Choosing a thought opens the Detective form for it.
- The Detective form has three parts: clues that make the thought feel true, clues that disprove it, and a realistic thought or self-statement. The realistic statement is required.
- A thought has at most one Detective. Saving a second time updates the same record; there are no past runs. Opening a thought that already has one shows its values for editing.
- After saving, a bottom sheet stays until the user dismisses it and sends them back to Thoughts, where they can rescore. The rescoring itself is not part of this change.
- A Detective can be deleted from its form, after a confirmation. The thought, its belief ratings and its other exercise records stay.
- The Exercises placeholder (AN-008) is removed.

## Capabilities

### New Capabilities
- `exercise-list`: how the user finds exercises: the cards in the Exercises area, the intro page for an exercise, and the invitation to capture a thought when none exist.
- `detective-exercise`: the Detective exercise: choosing a thought, the three parts, validation, one living record per thought, editing it, deleting it, and the sheet after saving.

### Modified Capabilities
- `app-navigation`: the Exercises area is no longer a placeholder, so the requirement "Empty areas show a placeholder" no longer applies to it.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | exercise-record-data | — | Store one record per thought and exercise, with its answers, and read and write it by thought and exercise |
| T002 | detective-form | T001 | Thought picker, the Detective form with validation, saving and editing, and the bottom sheet after saving, reachable by route |
| T003 | exercise-list-intro | T002 | Exercise cards, Detective intro page with Start, the no-thoughts message, and removing the Exercises placeholder |
| T004 | delete-detective | T001, T002 | Delete action and confirmation on the Detective form, and removing one record |

## Impact

- **Users and features** (from `GLOSSARY.md`): Me; Exercises (starter exercise Detective). Rescore is only pointed at, not changed.
- **Code**: `lib/db/` (new table, DAO with save, read and delete, schema version 3 with migration and snapshot), `lib/features/exercises/` (screens, widgets, providers, logic), `lib/app/router.dart`, and tests under `test/` mirroring them.
- **Dependencies**: none new.
- **GLOSSARY.md**: no update needed; its Exercise term, Detective row and Features row were already changed to match this change. The glossary's Open question on which starter exercises ship in v1 gets partly answered (Detective ships first) and can be revisited at archive.
- **ARCHITECTURE.md**: no update needed. Storing answers as one JSON text column per record is decided in T001's design under Decisions, not an architecture change.

### Out of scope

- Rescoring: how a new belief rating is set, and any prompt to do it.
- Showing a thought's exercise records on the thought detail or list.
- The other starter exercises and the supplements.
- Dark theme, export and backup.

### Assumptions

- "Clear" in "dropdown and clear" is read as easy to read, not as a clear button.
- Only the realistic statement is required. Clues may be left empty. Blank clue lines are dropped on save.
- Dismissing the bottom sheet by any means (its button, a tap outside it, a swipe, Back) lands on Thoughts.
- Delete is an app-bar action on the Detective form, shown only when the thought already has a Detective, and it asks for confirmation first.
- After deleting, the form closes. The picker no longer marks that thought as done, and opening it again starts an empty form.
- Deleting a Detective removes only that record; the thought, its belief ratings and its other exercise records stay.

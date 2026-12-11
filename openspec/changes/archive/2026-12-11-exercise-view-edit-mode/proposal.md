# Proposal

## Why

Opening a saved exercise currently drops the user straight into an editable form with outlined text fields, "+ Add clue" controls, and a Save button—cluttered to read back and awkward to show a therapist—unlike thoughts and form-based supplements, which separate read-only view mode from edit mode. In addition, the post-save `SavedSheet` adds an unnecessary extra step after every save when landing straight on the exercise's view screen is faster and cleaner.

## What Changes

- **Add read-only View mode for all four exercises** (`Control check`, `Body feelings`, `Detective`, `Brace yourself`), matching the clean card-and-heading style of `Assertiveness regulator`:
  - Show `ThoughtQuoteCard` at the top, followed by each applicable section heading and its saved answer in clean read-only cards or tonal pills.
  - Keep unanswered applicable sections visible with muted copy (`Not chosen yet`, `None chosen yet`, `Not written yet`, or `None written yet`), while continuing to omit non-applicable sections (such as `Letting go` in `Control check` when `In my control` is chosen).
  - App bar shows the exercise title and three actions in order: `Info`, `Edit` (pencil), and `Delete` (trash).
- **Separate View and Edit routes and navigation**:
  - View route: `/exercises/<slug>/thought/:thoughtId`; Edit route: `/exercises/<slug>/thought/:thoughtId/edit`.
  - Tapping an attempted exercise card on `ThoughtDetailScreen` opens its **View** screen.
  - Tapping a `Not yet attempted` exercise row opens its **Edit** screen directly with an empty form.
  - Tapping the pencil icon on View opens the **Edit** screen prefilled with the saved answers.
  - **Edit** screen app bar keeps the `Info` icon (so first-time users opening from `Not yet attempted` can still read the intro) and removes `Delete` (which now lives on the View screen).
- **Remove the `SavedSheet` post-save workflow** (`saved_sheet.dart`, `saved_checkmark.dart`, and the `exercise-saved-sheet` capability). **BREAKING**: saving any exercise no longer shows a "Saved" bottom sheet with `Go to thought` / `Not now`; instead, saving immediately opens that exercise's View screen:
  - Saving an edit opened from View pops back to View (showing the updated answers).
  - Saving a first-time exercise opened from `Not yet attempted` replaces the Edit route with the View screen, so Back from View returns directly to `ThoughtDetailScreen`.
- **Keep Delete on the View screen**: confirming Delete removes only that exercise record and returns to `ThoughtDetailScreen` (where the exercise moves back to `Not yet attempted`).

## Capabilities

### New Capabilities

_(none)_

### Modified Capabilities

- `control-check-exercise`: add read-only View screen (with Info, Edit, Delete app bar actions and muted copy for unanswered applicable parts); move Delete from the form to the View screen; saving returns to the View screen directly.
- `body-feelings-exercise`: add read-only View screen (with Info, Edit, Delete app bar actions, stacked place cards, and muted copy for unanswered parts); move Delete from the form to the View screen; saving returns to the View screen directly.
- `detective-exercise`: add read-only View screen (with Info, Edit, Delete app bar actions, stacked clue cards, and muted copy for unanswered parts); move Delete from the form to the View screen; saving returns to the View screen directly.
- `brace-yourself-exercise`: add read-only View screen (with Info, Edit, Delete app bar actions and muted copy for unanswered parts); move Delete from the form to the View screen; saving returns to the View screen directly.
- `thought-detail`: tapping an attempted exercise card opens that exercise's View screen (instead of its form); deleting from View returns to the thought detail; saving from Edit lands on View and going back returns to the thought detail with updated doneness / new card.
- `intro-sheet`: the info icon appears on every exercise's View screen (left of Edit and Delete) as well as on every exercise's Edit screen (sole app bar action).

### Retired Capabilities

- `exercise-saved-sheet`: every requirement is removed and the main spec is deleted at archive.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | exercise-view-edit-mode | — | Add shared view scaffold/section widgets and read-only View screens for all four exercises, wire `/edit` routes and ThoughtDetail navigation, update all four Edit screens (remove Delete and `SavedSheet`, save straight to View), delete `saved_sheet.dart` and `saved_checkmark.dart`, and update all tests |

## Impact

- **Users and features** (`GLOSSARY.md`): Me and Therapist; the `Exercises` feature gains clean read-only review screens and drops the post-save bottom sheet. Thought capture, Supplements, Diary, Exposures, Rescore, and Settings are unchanged.
- **Out of scope**: changing any exercise's questions, fields, validation, doneness calculation, or intro sheet copy; changing database schema, DAOs, or Backup JSON format; changing supplements or thought detail layout beyond card tap navigation.
- **Code**: `lib/app/router.dart`, `lib/features/exercises/` (add 4 view screens + shared view loader/section widgets; update `exercise_catalog.dart`, `exercise_form_loader.dart`, `thought_exercises_section.dart`, `not_yet_attempted_row.dart`, and all 4 `*_form_screen.dart`; delete `saved_sheet.dart` and `saved_checkmark.dart`), plus matching new/updated/deleted tests under `test/features/exercises/` and `test/features/thoughts/`.
- **Data**: no database schema change, no migration, no change to Backup export/import.
- **GLOSSARY.md**: no change needed (canonical terms and feature scope are unchanged).
- **UI**: yes, so `mockup.html` is expected. It covers the read-only View mode for all four exercises (`Control check`, `Body feelings`, `Detective`, `Brace yourself`—showing filled and partial states, with the `Info`, `Edit`, `Delete` app bar actions) and the updated `Edit` app bar (`Info` only).

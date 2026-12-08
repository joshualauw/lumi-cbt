# Proposal

## Why

A thought's date is whenever it was typed in. That is wrong for a CBT diary: the user often writes a thought down hours or days after the situation, and the card then shows the wrong day and sorts in the wrong place. The app needs the moment the situation happened, kept separate from the moment it was saved, so the diary reads in the order things actually happened and the rating history still records when each rating was really given.

## What Changes

- Every thought gets a date and time for when it happened. It starts at the current moment when a thought is captured, and the user can change it to any earlier moment. It cannot be later than now.
- The field is on the capture form, the edit form and the new-thought form inside an exercise's picker, because they share one form body.
- The thought card shows when it happened, in the same format as the old capture date, and no longer shows when it was saved.
- The Thoughts list, and the exercise picker that follows it, is ordered newest first by when the thought happened.
- Editing when a thought happened changes nothing else: the save time and the belief rating history stay as they were.
- Thoughts that already exist get their saved time as the time they happened, so nothing changes for them.

## Capabilities

### New Capabilities
- None. Everything here extends capabilities that already exist.

### Modified Capabilities
- `thought-capture`: a thought records when it happened, with a default, a picker, and no future moments; capture, edit and the exercise picker's form all carry it.
- `thought-list`: the card shows when it happened and the list is ordered by it.
- `exercise-thought-picker`: its newest-first order is by when the thoughts happened.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | happened-at-data | — | Store when a thought happened apart from when it was saved: new column, schema version 4 migration with backfill, DAO and list order |
| T002 | happened-at-field | T001 | Date and time field in the shared form (capture, edit, picker), the no-future rule, and the card showing the new date |

## Impact

- **Users and features** (from `GLOSSARY.md`): Me; Thought capture (the new field); Exercises (the picker's order follows the list order).
- **Code**: `lib/db/` (the thoughts table, schema version 4 with its migration and snapshot, the thoughts DAO), `lib/features/thoughts/` (input rules, the form body and a new date and time field, the card), `lib/features/exercises/screens/exercise_pick_screen.dart` (its create handler passes the date), and the matching tests under `test/`.
- **Dependencies**: none new.
- **GLOSSARY.md**: a small update is needed through `/domain-expert` at archive. A Thought gains "when it happened", for example as a term "Happened at", kept distinct from when it was captured. It is not edited here.
- **ARCHITECTURE.md**: no update needed. This uses the existing Drift migration approach.

### Out of scope

- Rescore, and any change to how belief rating history works.
- Changing what the save time means or showing it anywhere.
- Relative or fuzzy dates such as "last week".
- A date on exercise records, or on the Detective.

### Assumptions

- The field uses the standard Material date picker followed by the time picker, and the tappable field is at least 48dp tall.
- The earliest date the picker offers is 1 January 2000.
- Backfill: each existing thought's happened time is set to its saved time, in the migration itself, so every thought has a value and the column is required.
- Future moments are not allowed. Saving one shows an error on the field and saves nothing, on capture and on edit alike.
- Cancelling either picker keeps the value the field had.
- The card line keeps the existing `DD/MM/YYYY HH:mm` format and has no label.
- Ties in the list order are broken by the save time, then the id, so the list never reshuffles.

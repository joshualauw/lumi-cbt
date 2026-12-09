# Proposal

## Why

Lumi asks for "when it happened" on every thought, but in use the saved time is all the user needs. The extra field costs a date picker and a time picker on three forms, a "not in the future" rule, and a second date to keep in step with the first. Dropping it and relying on the saved time makes capture quicker and the model simpler.

## What Changes

- **Dates:** the date and time Lumi shows and sorts by is the time the thought was saved (created at). It is set once, at save, and never changes: not by editing, not by a rescore.
- **Forms:** the date and time field is removed from the capture form, the edit form and the exercise picker's new-thought form, together with the "not in the future" rule.
- **Thought list:** each card shows the saved date and time (same `DD/MM/YYYY HH:mm` format) aligned to the card's right edge, on the card's bottom line. Newest first by saved time, then by id.
- **Thought detail and exercise picker:** the detail's grey card shows the saved date and time, and the picker orders thoughts newest first by saved time.
- **Database:** schema 5 to 6 drops `thoughts.happened_at`. Thoughts where the user had picked an earlier "happened" moment lose it for good: they show their saved time, and their position in the list may change.
- **Backup:** the backup file stops writing `happenedAt`. The importer no longer requires it and ignores any field it does not know, so every backup made so far still imports. `formatVersion` stays 1.
- **Removed:** the requirement "A thought records when it happened" and its scenarios.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-capture`: edit and picker-create no longer include when it happened; the "records when it happened" requirement is removed; a new requirement says a thought's date is its saved time and has no field.
- `thought-list`: rows show the saved date at the right edge; order is by saved time; backdating scenarios are removed.
- `thought-detail`: the grey card shows the saved date and time.
- `exercise-thought-picker`: order is newest first by saved time.
- `rescore`: the "happened time" scenario is removed because that time no longer exists.
- `data-backup`: a new requirement that import ignores fields it does not know, including `happenedAt` in older files.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | date-from-saved-time | — | List, detail and picker show and sort by the saved time; the right-aligned date on the list card. No schema change yet |
| T002 | forms-without-date | T001 | Remove the date field, `ThoughtInput.happenedAt`, the future-time rule and the DAO parameters from capture, edit and the picker form |
| T003 | drop-happened-at-column | T002 | Schema 5 to 6 migration that drops the column, snapshot and migration test, remove `happenedAt` from the table, DAO and backup codec, import ignores unknown fields |

The order differs from a "database first" split on purpose: while the column still exists, T001 and T002 leave the app compiling and every test green, and T003 only deletes what nothing uses any more.

## Impact

- **Users and features** (GLOSSARY.md): Me; Thought capture, the Thoughts list and the exercise picker.
- **Out of scope**: showing the saved time anywhere new, a relative date such as "yesterday", editing the saved time, and any change to the date format.
- **Before installing the new build**: export a backup from the app (Settings, Export data). Dropping the column cannot be undone, and the backup keeps `happenedAt` in files made before this change, though no longer read.
- **Code**: `lib/db/` (table, DAO, migration step, `app_database.steps.dart` and generated files, `drift_schemas/`, `test/drift/`), `lib/features/thoughts/` (form body, `ThoughtInput`, new, edit and quote-card widgets, `thought_row.dart`, delete `happened_at_field.dart`), `lib/features/exercises/screens/exercise_pick_screen.dart`, `lib/features/settings/logic/backup_codec.dart`. Tests mirror these under `test/`.
- **Data**: schema 5 to 6, which drops a column and loses the user-chosen happened-at values.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: the term "Happened at" is replaced by "Created at": when the thought was saved, never changed, and the date Lumi shows and sorts thoughts by; the Thought term and the Thought capture feature row drop "when it happened".
- **ARCHITECTURE.md**: no change expected.
- **UI**: yes, so `mockup.html` is expected. It covers the thought list card with the right-aligned date, the capture and edit forms without the date field, and the detail's grey card.

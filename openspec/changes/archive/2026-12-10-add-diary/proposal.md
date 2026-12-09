# Proposal

## Why

Lumi captures anxious thoughts one at a time, but nothing records how a whole day felt. The therapist can see the work on thoughts, not the pattern of the user's mood over weeks. A short daily check-in (one mood and a few lines about what happened) gives that pattern, and a month calendar makes it visible at a glance.

## What Changes

- **New area:** a fifth bottom-bar item, **Diary**, in the middle (third of five: Thoughts, Exercises, Diary, Supplements, Settings).
- **One entry per day:** each calendar day (the phone's local date) holds at most one entry, with a **mood** and optional text. Saving on a day that already has an entry changes it; it never adds a second.
- **Mood:** required, six steps from 0 to 5, shown as simple, calm emoji from a sad face to a happy face. Each has a spoken name (Awful, Bad, Meh, Okay, Good, Great). Numbers are never shown.
- **Month calendar:** the Diary screen is one month grid that opens on the current month with today selected. Each day with an entry shows its mood emoji; a day without one, up to today, shows a colourless placeholder emoji (😶) so empty days read as not filled yet, and future days show only their number. The user can step to the previous and next month, and jump back with a Today button. Future days are shown but cannot be selected; the next-month step stops at the current month.
- **Day panel:** under the calendar, the selected day's entry is shown in full, with its date, mood and text. A day with nothing written shows a short message and an **Add entry** button.
- **Edit screen:** a separate screen for one day, with the six-emoji mood picker and a multi-line text field. Mood is required, text is optional. Past days can be filled in or changed at any time.
- **Delete:** a trash icon on the day panel asks first, then removes that day's entry.
- **Data:** a new `diary_entries` table (schema version 8) keyed by a unique day, with mood, text and timestamps.
- **Backup:** the backup carries the entries in an optional `diaryEntries` list, so older backups still import and leave the Diary empty. Import checks the list; Delete everything and the Settings tile text include diary entries.

## Capabilities

### New Capabilities

- `diary-calendar`: the Diary area's month grid, month stepping, today, selection, mood emoji on days, and the rule that future days cannot be chosen.
- `diary-entry`: the mood scale, the day panel, adding, editing and deleting one day's entry, and the one-entry-per-day rule.

### Modified Capabilities

- `app-navigation`: five items in the bottom bar, with Diary in the middle, after Exercises.
- `data-backup`: the file carries diary entries as an optional list, checks them on import, and replaces them with everything else.
- `delete-everything`: the modal and the wipe include diary entries.
- `settings`: the Delete everything tile description includes diary entries.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | diary-data | — | `diary_entries` table, schema 8 migration, the DAO (save by day, delete, watch a month), the mood scale and day-key helpers |
| T002 | diary-calendar | T001 | Diary nav item (third of five) and route, the Diary screen with the month grid, month stepping, Today, selection, mood emoji, the empty-day placeholder and future days |
| T003 | diary-entry-view | T002 | The day panel: full entry, empty message, and delete with confirmation; Add entry is shown but arrives with T004 |
| T004 | diary-entry-edit | T003 | The edit screen with the mood picker and text, required mood, save by day, past days, Add entry and the edit pencil |
| T005 | diary-backup | T004 | Backup export and import of entries, import checks, Delete everything and the Settings tile text, with a round-trip check |

T003 shows the empty message without its button and no pencil, because there is nowhere to write yet; T004 adds both.

## Impact

- **Users and features** (GLOSSARY.md): Me; a new Diary feature. It is not tied to a thought, like Supplements, but is a dated daily record, unlike them.
- **Out of scope**: reminders or notifications, a list view or a view toggle, month statistics or streaks, search, writing for future days, a jump-to-month picker, week start choice (weeks start on Monday), more than one entry per day, mood history within a day, sharing or exporting for the therapist, and tying an entry to a thought.
- **Code**: `lib/features/diary/` (screens, widgets, providers, logic), `lib/db/tables/diary_entries.dart` and a new DAO, `lib/db/app_database.dart` (schema 8), `lib/db/daos/backup_dao.dart`, `lib/features/settings/logic/backup_codec.dart` and the Delete everything text in `lib/features/settings/`, `lib/app/router.dart` and `lib/app/app_shell.dart`. Tests mirror these under `test/`, and `drift_schemas/` gets a version 8 snapshot with its migration test.
- **Data**: one new table and a migration from version 7; existing data is untouched. The backup format stays at version 1, because the new list is optional.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: a Diary feature row; new terms **Diary entry** (one day's mood and optional text, one per day, kept by the phone's local date) and **Mood** (a rating from 0 to 5 for how the day felt, shown as an emoji, not a belief rating); the Backup and Delete everything terms gain "diary entry"; Feature table for Settings unchanged.
- **ARCHITECTURE.md**: will change at archive, through `/architect`. Proposed: Areas become five (Thoughts, Exercises, Diary, Supplements, Settings); Structure lists a `diary` feature folder; Storage notes the `diary_entries` table with a unique local-date day key and the optional `diaryEntries` backup list; Libraries notes that the month grid is custom, with no calendar package.
- **UI**: yes, so `mockup.html` is expected. It covers the five-item bar, the month calendar in each day state, the day panel (entry, long entry, empty), month navigation and Today, the edit screen (empty, filled, mood error), the delete confirmation, and the updated Delete everything text.

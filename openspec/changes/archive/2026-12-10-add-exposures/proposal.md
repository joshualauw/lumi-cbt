# Proposal

## Why

A thought is the same fear coming back in different situations, for example "I might look out of place" at every event. The way through it is to face it again and again and see how it really goes, against what the mind predicted. Lumi records the thought and the belief in it, and the Diary records the day, but nothing connects a day to the thought it faced, and nothing keeps how it went. This change adds that link, with a score and a note for each time.

## What Changes

- **Exposure:** a new record meaning "on this day I faced this thought": the thought, the day, a **score** from 0 to 10 for how it went (10 is great) and an optional **note**. A day can hold several exposures, one per thought, and a thought can have many exposures over many days.
- **In the Diary:** under a day's entry panel, an **Exposures** card lists that day's exposures and has an **Add exposure** button. It works for any day up to today, with or without a diary entry for that day.
- **Adding:** Add exposure opens a sheet to pick which thought was faced, then a **How did it go?** dialog with a 0 to 10 slider (0 = badly, 10 = great, unset until moved) and a note field. Save needs a score.
- **One per thought per day:** picking a thought that already has an exposure on that day opens that exposure to edit; it never makes a second.
- **Editing and deleting:** each exposure row has a menu with Edit and Delete. Delete asks first.
- **In the thought detail:** an **Exposures** section lists every exposure of the thought, newest first, each with its date, score and note. The list has a maximum height and scrolls inside itself, so the Exercises below keep their place. Tapping one jumps to the Diary with that day shown and selected. With none yet, a short message says where to add one.
- **Scale:** the score runs the other way from the belief rating, so it is never drawn beside it as if comparable.
- **Data:** a new `exposures` table (schema version 9) linked to its thought, deleted with it. Unique per thought and day.
- **Backup:** an optional `exposures` list that older backups may lack, checked on import. Delete everything and the Settings tile text include exposures.

## Capabilities

### New Capabilities

- `exposures`: facing a thought on a day: the Diary's Exposures card, picking a thought, the score and note dialog, one per thought per day, editing, deleting, and accessibility.
- `exposure-history`: the thought detail's Exposures section and the jump from one of its rows to that day in the Diary.

### Modified Capabilities

- `data-backup`: the file carries exposures as an optional list, checks them on import, and replaces them with everything else.
- `delete-everything`: the modal and the wipe include exposures.
- `settings`: the Delete everything tile description includes exposures.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | exposure-data | — | `exposures` table, schema 9 migration, the DAO (save by thought and day, delete, watch a day, watch a thought), score constants |
| T002 | exposure-dialog | T001 | The reusable 0 to 10 score slider with its own labels, the thought picker sheet, and the How did it go? dialog for adding and editing |
| T003 | diary-exposures | T002 | The Exposures card under the day panel: rows, empty message, Add exposure, the row menu with Edit and Delete |
| T004 | thought-exposures | T003 | The Exposures section on the thought detail and the jump to a day in the Diary |
| T005 | exposure-backup | T004 | Backup export and import of exposures, import checks, Delete everything and the Settings tile text, with a round-trip check |

## Impact

- **Users and features** (GLOSSARY.md): Me; Thought capture and the Diary gain a link to each other. Exercises are untouched.
- **Out of scope**: changing Predict and test (it keeps all four parts for now), adding an exposure from the thought detail, markers on the calendar for days with exposures, charts or averages of scores, a second exposure for one thought on one day, a score shown beside the belief rating, reminders, and exposures on days after today.
- **Code**: `lib/db/tables/exposures.dart` and a new DAO, `lib/db/app_database.dart` (schema 9), `lib/features/exposures/` (screens, widgets, providers, logic), `lib/features/diary/` (the Exposures card, a way to show a given day), `lib/features/thoughts/screens/thought_detail_screen.dart`, `lib/features/thoughts/widgets/rating_picker.dart` (labels become parameters), `lib/db/daos/backup_dao.dart`, `lib/features/settings/logic/backup_codec.dart` and the Delete everything text in `lib/features/settings/`. Tests mirror these under `test/`, and `drift_schemas/` gets a version 9 snapshot.
- **Data**: one new table with a foreign key to thoughts, and a migration from version 8; existing data is untouched. The backup format stays at version 1, because the new list is optional.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: a new term **Exposure** (one day on which the user faced a thought, with a score from 0 to 10 for how it went and an optional note; at most one per thought per day; not a belief rating; avoid challenge, attempt); **Situation** loosened to also cover a general kind of situation, since a thought can now be reused across days; the Features table gains Exposures under the Diary row or as its own row; Backup and Delete everything gain "exposure".
- **ARCHITECTURE.md**: only the Storage row would change, to name the `exposures` table and the optional `exposures` backup list. Whether to propose it is decided at archive, with the user.
- **UI**: yes, so `mockup.html` is expected. It covers the Diary day with the Exposures card (rows, empty), the row menu and delete confirmation, the thought picker sheet (with a logged thought, and with no thoughts), the How did it go? dialog (unset, filled, editing), the thought detail's Exposures section (rows, empty), the jump to the Diary, and the updated Delete everything text.

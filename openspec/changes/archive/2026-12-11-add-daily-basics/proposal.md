# Proposal

## Why

Sleep, movement, and eating directly affect day-to-day mood and energy (and are core daily logs in the CBT workbook's depression section), but the Diary currently only records a mood, a free-text note, and exposures. Adding a lightweight, combined Daily basics log to the Diary lets the user track all three in one place without crowding the screen with three separate cards.

## What Changes

- Add a `Daily basics` record per local calendar day (`YYYY-MM-DD`, at most one per day), storing optional values and optional notes for:
  - **Sleep**: hours from `1.0` to `12.0` in `0.5`-hour steps, plus an optional note.
  - **Movement**: `None`, `Light`, or `Active`, plus an optional note.
  - **Eating**: `Bad`, `Okay`, or `Good`, plus an optional note.
- Show a single **Daily basics** card on the Diary screen below the day's diary entry panel and above the Exposures card (vertical stack as the default layout). When partially logged, unlogged items appear muted; when nothing is logged, the card shows an empty message and a `Log daily basics` button.
- Add a dedicated **Daily basics** form screen (`/diary/:day/basics`) where all three sections are optional and can be saved partially, edited in place, or deleted via the standard delete confirmation.
- Include `dailyBasics` in Backup export/import (keeping older backups without `dailyBasics` importable) and clear daily basics in `Delete everything`.
- In `mockup.html`, also include an alternative segmented-tabs / swipeable card layout preview marked as `(alternative)` for visual comparison only (not in specs or implementation).

## Capabilities

### New Capabilities

- `daily-basics`: Lets the user log, edit, and delete daily sleep, movement, and eating (each with an optional note) in one combined card and form on the Diary for any day up to today.

### Modified Capabilities

- `data-backup`: Export and import the `dailyBasics` list with validation, while remaining compatible with older backups that omit `dailyBasics`.
- `delete-everything`: Mention daily basics in the Delete everything confirmation and delete all daily basics rows in the same transaction.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | `storage-and-backup` | — | Add `daily_basics` Drift table (v12 migration), DAO, Riverpod providers, Backup JSON export/import support, and Delete everything support. |
| T002 | `daily-basics-ui` | T001 | Add `DailyBasicsCard` on Diary (between DayPanel and ExposuresCard), `DailyBasicsScreen` at `/diary/:day/basics`, and widget tests. |

## Impact

- **Users affected (GLOSSARY.md):** Me (the user), Therapist (sees daily context alongside mood).
- **Features affected (GLOSSARY.md):** Diary, Settings (Backup and Delete everything).
- **Code affected:**
  - `lib/db/` (new `DailyBasics` table, `DailyBasicsDao`, `AppDatabase` schemaVersion 12 + migration, `BackupDao`).
  - `lib/features/diary/` (new `DailyBasicsCard`, `DailyBasicsScreen`, pure-Dart models/validators, Riverpod providers, `DiaryScreen` layout).
  - `lib/features/settings/` (backup JSON serializer/validator, Delete everything dialog copy).
  - `lib/app/router.dart` (new `/diary/:day/basics` route).
  - `drift_schemas/` and `test/` (migration test, DAO/backup/delete tests, widget tests).
- **Out of scope:** Emotional eating trigger/food logs, bedtime/wake-up time pickers, before/after mood scales on movement, calendar cell badges for daily basics, and implementing the alternative tabbed/swipeable Diary layout (mockup-only preview; requires `/opsx-update` if chosen later).
- **Foundation docs:**
  - `GLOSSARY.md`: **Yes** — add `Daily basics` (and update `Diary`, `Backup`, and `Delete everything` descriptions) via `/domain-expert` after archive.
  - `ARCHITECTURE.md`: **No** — no new library, folder rule, storage mechanism, or cross-cutting architectural change.
- **UI / Mockup:** **Yes** — `mockup.html` is expected, showing the default vertical Diary layout, the Daily basics form, and a labelled `(alternative)` segmented-tabs/swipeable Diary preview.

# Proposal

## Why

Estimating sleep on a 0.5-hour slider is guesswork. Adding a **Start sleep / Wake up / Cancel** live timer at the top of **Diary**—alongside manual **Bedtime** and **Wake up** time pickers in **Daily basics**—lets the user capture actual sleep duration with one tap at night and one tap in the morning, while keeping manual entry or edits on any day clear and unambiguous.

## What Changes

- **Live sleep timer at the top of Diary** (above the month calendar):
  - **Start sleep** button when idle, persisting `sleepStartedAt` in `app_settings` immediately so closing the app or rebooting does not lose the start time.
  - **Wake up** and **Cancel** buttons when a sleep session is active: **Cancel** clears `sleepStartedAt` without logging anything (to redo, tap **Start sleep** again); **Wake up** stops the timer and saves the measured duration (`sleepStart`, `sleepEnd`, `sleepHours`) onto today's Daily basics log.
- **Replace the 0.5-hour Sleep slider in Daily basics** with manual **Bedtime** & **Wake up** time pickers (available on today and any past day), automatically computing duration across midnight (e.g. `23:30` to `07:00` = `7 h 30 m`), plus **Clear** to unset sleep.
- **Database & Backup (Drift schema v14 → v15)**:
  - Add nullable `sleepStart` and `sleepEnd` epoch-millisecond columns to `DailyBasics` (keeping `sleepHours` as exact decimal hours, relaxing validation from `1.0–12.0` in `0.5` steps to `> 0.0` and `<= 24.0`).
  - Format durations cleanly in hours and minutes (e.g. `7 h 20 m`, or `7 h` when whole hours).
  - Include optional `sleepStart` and `sleepEnd` in Backup export/import while keeping backward compatibility with older backups that only have `sleepHours`.
- **Summary `SleepBucket` adjustment**:
  - Update `SleepBucket.fromHours` from `0.5`-stepped ranges to continuous ranges (`Good`: `7.0 <= h <= 9.0`, `Okay`: `6.0 <= h < 7.0` or `9.0 < h <= 10.0`, `Poor`: `h < 6.0` or `h > 10.0`) so non-half-hour durations like `6.75 h` classify cleanly.

## Capabilities

### Modified Capabilities

- `daily-basics`: Add a live Start sleep / Wake up / Cancel timer at the top of Diary and replace the 0.5-hour sleep slider in Daily basics with manual Bedtime / Wake up time pickers and exact duration formatting.
- `data-backup`: Relax `sleepHours` validation to `> 0.0` and `<= 24.0` (continuous, no 0.5 step) and round-trip optional `sleepStart` and `sleepEnd` timestamps.
- `summary`: Update `SleepBucket` ranges to continuous hour intervals so non-half-hour sleep durations classify without gaps.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | sleep-timer-storage-and-logic | — | Add Drift v15 `sleepStart`/`sleepEnd` columns + migration, `AppSettingsDao.deleteSetting`, continuous sleep validation/formatting/bucketing, and Backup JSON support. |
| T002 | sleep-timer-daily-basics-ui | T001 | Add `SleepTimerBar` at the top of `DiaryScreen` (Start sleep / Wake up / Cancel), replace `SleepSlider` with manual Bedtime / Wake up pickers (`SleepTracker`) in `DailyBasicsScreen`, and update tests. |

## Impact

- **GLOSSARY.md**: Proposed post-archive update on **Daily basics** term (`1–12 h in 0.5 h steps` → `optional sleep tracked via Diary timer or bedtime/wake-up times`).
- **Out of scope**: Background OS foreground-service notifications, automatic phone-lock/screen-off sleep detection, and multi-nap per-day tracking.
- **Affected code/data**: `lib/db/tables/daily_basics.dart`, `lib/db/app_database.dart`, `lib/db/app_database.steps.dart`, `drift_schemas/`, `lib/db/daos/daily_basics_dao.dart`, `lib/db/daos/app_settings_dao.dart`, `lib/features/settings/logic/backup_codec.dart`, `lib/features/diary/logic/daily_basics.dart`, `lib/features/diary/widgets/sleep_timer_bar.dart`, `lib/features/diary/widgets/sleep_tracker.dart`, `lib/features/diary/screens/diary_screen.dart`, `lib/features/diary/screens/daily_basics_screen.dart`, `lib/features/summary/logic/mood_summary.dart`, and mirrored tests.
- **UI**: yes

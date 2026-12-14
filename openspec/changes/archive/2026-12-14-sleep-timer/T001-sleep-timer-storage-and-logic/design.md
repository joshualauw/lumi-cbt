---
status: done
depends_on: []
---

# Design

## Context

`DailyBasics` (Drift schema v14) stores `sleepHours` as `RealColumn` validated to `1.0–12.0` in `0.5` steps (`isValidSleepHours`). `BackupCodec` (`lib/features/settings/logic/backup_codec.dart`) validates and serializes `dailyBasics` using the same rule. `AppSettingsDao` stores device-local preferences (`watchSetting`, `saveSetting`) but has no `deleteSetting` method yet.

## Goals / Non-Goals

**Goals:**
- Bump Drift `schemaVersion` from `14` to `15`, adding nullable `sleepStart` (`IntColumn`) and `sleepEnd` (`IntColumn`) epoch-millisecond columns to `DailyBasics`, generating `drift_schemas/drift_schema_v15.json`, `app_database.steps.dart`, and `app_database.g.dart` via `build_runner` + `drift_dev make-migrations`.
- Add `deleteSetting(String key)` on `AppSettingsDao`.
- Update `DailyBasicsDao.saveForDay` to accept optional `sleepStart` / `sleepEnd` alongside `sleepHours` and validate continuous `sleepHours` (`> 0.0` and `<= 24.0`).
- Add pure-Dart sleep timer/time-pair helpers in `lib/features/diary/logic/daily_basics.dart` (`computeSleepWindow(wakeDate, startTime, endTime)`, `formatSleepHours(hours)` formatting exact hours and minutes like `7 h 20 m` or `7 h`).
- Update `BackupCodec` to serialize/deserialize optional `sleepStart`/`sleepEnd` and validate continuous `sleepHours` (`> 0 && <= 24`) + `sleepEnd > sleepStart`.
- Update `SleepBucket.fromHours` in `lib/features/summary/logic/mood_summary.dart` to continuous intervals (`Okay`: `6.0 <= h < 7.0 || 9.0 < h <= 10.0`).

**Non-Goals:**
- Changing `DiaryEntries` or `AppSettings` table schemas.
- UI widgets or screens (handled in T002).

## Decisions

1. **Active sleep session stored in `AppSettings` (`sleep_timer_started_at`)**:
   - Storing the active `sleepStartedAt` epoch-ms string in `AppSettings` keeps it device-local, excluded from Backup, untouched by Delete everything, and resilient to app close or phone restart with zero background services.
   - `AppSettingsDao.deleteSetting(key)` deletes the row when Wake up or Clear ends the session.

2. **Midnight-crossing math (`computeSleepWindow`)**:
   - Given `wakeDate` (`YYYY-MM-DD`), `bedtime` (`TimeOfDay`), and `wakeTime` (`TimeOfDay`):
     - `end = DateTime(wakeDate.year, wakeDate.month, wakeDate.day, wakeTime.hour, wakeTime.minute)`.
     - Candidate `start` on `wakeDate` with `bedtime`: if `!start.isBefore(end)` (e.g. `23:30` vs `07:00`, or `07:00` vs `07:00`), subtract 1 calendar day (`DateTime(wakeDate.year, wakeDate.month, wakeDate.day - 1, bedtime.hour, bedtime.minute)`).
     - `hours = end.difference(start).inMinutes / 60.0` (clamped/validated `> 0 && <= 24`).

3. **Duration formatting (`formatSleepHours`)**:
   - Convert `hours` to total minutes `(hours * 60).round()`.
   - `h = totalMinutes ~/ 60`, `m = totalMinutes % 60`.
   - If `m == 0`, return `'$h h'`; if `h == 0`, return `'$m m'`; otherwise return `'$h h $m m'`.
   - Existing `7.5` renders as `7 h 30 m`, `8.0` renders as `8 h`.

## Risks / Trade-offs

- **Existing migration tests in `test/drift/`** -> Regenerating `drift_schemas/` and `app_database.steps.dart` with `drift_dev make-migrations` keeps schema step tests green.
- **Older backups with `7.5` and no `sleepStart`/`sleepEnd`** -> `BackupCodec` treats `sleepStart` and `sleepEnd` as optional, so old backups import cleanly.

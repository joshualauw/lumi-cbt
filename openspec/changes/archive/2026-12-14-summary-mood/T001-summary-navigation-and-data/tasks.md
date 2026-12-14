# Tasks

## 1. Summary Navigation Branch

- [x] 1.1 [feat] Add `Summary` as the fifth bottom-bar destination between `Supplements` and `Settings` in `lib/app/app_shell.dart` (`Icons.insights_outlined` / `Icons.insights`) and wire `/summary` shell branch in `lib/app/router.dart` with an initial `SummaryScreen` scaffold (mockup: `f1`) — verify `flutter analyze` passes
- [x] 1.2 [test] Update and expand app navigation widget tests in `test/app/` for the five-item bottom bar order, 48dp height fit, Summary selection, and Diary startup default — verify `flutter test test/app/` passes (covers AN-001, AN-004, AN-005, AN-007, AN-008, AN-009, AN-010, AN-011, AN-014, AN-015, AN-016, AN-017, AN-018, AN-019, AN-020, AN-021, AN-022)

## 2. Theme Series Colors

- [x] 2.1 [feat] Create `lib/theme/summary_colors.dart` defining `summaryMoodColor`, `summarySleepColor`, `summaryMovementColor`, and `summaryEatingColor` (matching mockup `f1`–`f3`) and register them in `test/theme/fixed_colors_contrast_test.dart` — verify `flutter analyze` passes
- [x] 2.2 [test] Run theme guard and contrast tests (`test/theme/`) confirming all four summary colors meet >= 3:1 contrast in light and dark themes with zero hard-coded colors outside `lib/theme/` — verify `flutter test test/theme/` passes

## 3. DAO Range Queries

- [x] 3.1 [feat] Add `watchRange(String startDay, String endDay)` to `lib/db/daos/diary_entries_dao.dart` and `lib/db/daos/daily_basics_dao.dart` returning entries ordered ascending by `day` — verify `flutter analyze` passes
- [x] 3.2 [test] Add Drift in-memory DAO unit tests in `test/db/daos/` covering inclusive month and week bounds, cross-month/year ranges, empty ranges, and live stream updates on insert/edit/delete — verify `flutter test test/db/daos/` passes (covers SU-036, SU-037)

## 4. Pure-Dart Month/Week Period & Mood Summary Logic

- [x] 4.1 [feat] Create `lib/features/summary/logic/summary_period.dart` implementing `SummaryMonth` (`previous`/`next`, `isCurrentMonth`, `weeks(maxDay)`, default week selection) and Monday–Sunday `SummaryWeek` (`days`, same-month / cross-month / cross-year labels) — verify `flutter analyze` passes
- [x] 4.2 [test] Add unit tests in `test/features/summary/logic/summary_period_test.dart` covering month stepping, current-month cap, overlapping Monday–Sunday week lists (4–6 weeks), within-month bounds, default week selection, and cross-month/year labels — verify `flutter test test/features/summary/logic/summary_period_test.dart` passes (covers SU-003, SU-004, SU-005, SU-006, SU-007, SU-038, SU-039, SU-040, SU-043)
- [x] 4.3 [feat] Create `lib/features/summary/logic/mood_summary.dart` implementing `SleepBucket` (`Good` 7.0–9.0 h = 3, `Okay` 6.0–6.5 / 9.5–10.0 h = 2, `Poor` <6.0 / >10.0 h = 1), `MoodWeekTrend` (`0–5` mapping: Mood `0..5`, Basics `0.0 / 2.5 / 5.0`), and `MoodMonthStats` (month-scoped counts, averages excluding unlogged days with Mood `0–5` and Basics `1–3`, ignoring notes-only Daily basics) — verify `flutter analyze` passes
- [x] 4.4 [test] Add unit tests in `test/features/summary/logic/mood_summary_test.dart` covering sleep boundaries, `0–5` alignment (`0.0`, `2.5`, `5.0`, Mood integers), gaps, partial/notes-only basics, monthly averages excluding unlogged days, and empty-month / empty-week detection — verify `flutter test test/features/summary/logic/mood_summary_test.dart` passes (covers SU-010, SU-011, SU-012, SU-013, SU-014, SU-015, SU-018, SU-019, SU-028, SU-029, SU-030, SU-031, SU-032, SU-033, SU-035)

## 5. Summary Riverpod Providers

- [x] 5.1 [feat] Create `lib/features/summary/providers/summary_providers.dart` with `summaryTodayProvider`, `selectedSummaryMonthProvider`, `selectedSummaryWeekProvider`, `monthMoodStatsProvider`, and `weekMoodTrendProvider` — verify `flutter analyze` passes
- [x] 5.2 [test] Add provider tests in `test/features/summary/providers/summary_providers_test.dart` using an in-memory Drift database verifying month/week state transitions (month reset to current/first week) and reactive updates when entries are saved or deleted — verify `flutter test test/features/summary/providers/` passes (covers SU-003, SU-004, SU-005, SU-036, SU-037, SU-038, SU-039, SU-040, SU-043)

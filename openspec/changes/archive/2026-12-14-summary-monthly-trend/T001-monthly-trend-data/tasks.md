# Tasks

## 1. Simplify Period Math to Month-Only

- [x] 1.1 [refactor] Remove `SummaryWeek` and week-range helpers from `lib/features/summary/logic/summary_period.dart`, keeping `SummaryMonth` (`previous`, `next`, `isCurrentMonth`, `startKey`, `endKey`, `daysInMonth`, `label`) — verify `flutter analyze` passes
- [x] 1.2 [test] Update `test/features/summary/logic/summary_period_test.dart` to cover `SummaryMonth` stepping, bounds, and `daysInMonth` — verify `flutter test test/features/summary/logic/summary_period_test.dart` passes (covers SU-038, SU-039, SU-040)

## 2. Native-Score Monthly Summary Aggregation & Provider

- [x] 2.1 [feat] Replace `MoodWeekTrend` / `MoodMonthStats` with `MoodMonthSummary` in `lib/features/summary/logic/mood_summary.dart` storing native daily score lists (`moodScores` `0..5`, `sleepScores` `1..3`, `movementScores` `1..3`, `eatingScores` `1..3` of length `daysInMonth`) alongside month counts and averages (ignoring notes-only Daily basics) — verify `flutter analyze` passes
- [x] 2.2 [test] Update `test/features/summary/logic/mood_summary_test.dart` to cover native `0–5` / `1–3` daily series, gaps, partial/notes-only basics, and monthly counts/averages — verify `flutter test test/features/summary/logic/mood_summary_test.dart` passes (covers SU-010, SU-011, SU-012, SU-016, SU-017, SU-018, SU-019, SU-028, SU-029, SU-030, SU-031, SU-032, SU-033, SU-035)
- [x] 2.3 [feat] Update `lib/features/summary/providers/summary_providers.dart` to remove `selectedSummaryWeekProvider` / `weekMoodTrendProvider` and expose `monthMoodSummaryProvider(SummaryMonth)` — verify `flutter analyze` passes
- [x] 2.4 [test] Update `test/features/summary/providers/summary_providers_test.dart` for `selectedSummaryMonthProvider` and `monthMoodSummaryProvider` live reactivity — verify `flutter test test/features/summary/providers/` passes (covers SU-036, SU-037, SU-038, SU-039, SU-040)

# Tasks

## 1. Monthly Trend Card (`W1`–`W4`, Single-Select, Native Scale, No Tap)

- [x] 1.1 [feat] Rebuild `MoodTrendCard` (`lib/features/summary/widgets/mood_trend_card.dart`) as `Monthly trend` with single-select metric chips (`Mood` default, tapping active chip keeps it selected), native Y-axis (`5..0` for Mood, `3..1` for Sleep/Movement/Eating), `28–31` daily points with `W1`–`W4` bottom labels and subtle band dividers, gaps on unlogged days, no-logs message when the selected metric has zero entries, and zero tap/day-detail behavior (mockups: `f1`, `f2`) — verify `flutter analyze` passes
- [x] 1.2 [test] Update `test/features/summary/widgets/mood_trend_card_test.dart` to cover default `Mood` on `0–5` axis with `W1`–`W4`, switching to `Sleep`/`Movement`/`Eating` on `1–3` axis, keeping active chip selected on re-tap, no-logs message, and verifying tapping the plot opens no day readout — verify `flutter test test/features/summary/widgets/mood_trend_card_test.dart` passes (covers SU-016, SU-017, SU-018, SU-019, SU-045, SU-046, SU-047, SU-048, SU-049, SU-050)

## 2. Summary Screen Integration & Intro Sheet Copy

- [x] 2.1 [feat] Update `lib/features/summary/screens/summary_screen.dart` (and `test/app/app_shell_test.dart` overrides if needed) to wire `monthMoodSummaryProvider`, remove week-navigation callbacks, and update `About Summary` copy to describe the monthly summary (mockups: `f1`, `f3`) — verify `flutter analyze` passes
- [x] 2.2 [test] Update `test/features/summary/screens/summary_screen_test.dart` to cover month-scoped `Monthly trend` + breakdown cards, empty-month state, live updates, and `About Summary` sheet — verify `flutter test test/features/summary/ test/app/ test/theme/` passes (covers IS-040, SU-034, SU-035, SU-036, SU-037, SU-038, SU-039, SU-040, SU-042)

## Workflow follow-up

- Delete the throwaway mockup script `test/mockups/summary-monthly-trend_mockup.dart` after UI tasks are implemented (keep `openspec/changes/summary-monthly-trend/mockup.html` and `openspec/changes/summary-monthly-trend/frames/*.png`).
- Run `flutter analyze` and `flutter test` across the full suite before archiving.
- Run `/opsx-archive` once all tasks are complete.

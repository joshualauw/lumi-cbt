# Tasks

## 1. Summary Screen Shell, Type Selector, Month Controls & About Sheet

- [x] 1.1 [feat] Implement `SummaryScreen` in `lib/features/summary/screens/summary_screen.dart` with AppBar (`Summary` + `InfoIconButton` named `About Summary` opening `showIntroSheet` with `Icons.insights` and `What's here`), `Mood` summary-type selector (`ChoiceChip` with `showCheckmark: false`), top **Month** `<` / label / `>` bar (48dp buttons, `Next` disabled on current month), and calm empty-month state (mockups: `f1`, `f4`, `f5`) — verify `flutter analyze` passes
- [x] 1.2 [test] Add widget tests in `test/features/summary/screens/summary_screen_test.dart` covering Mood default selector, month navigation, disabled Next on current month, 48dp month button targets, month change clearing day selection, empty-month state (including notes-only Daily basics), and `About Summary` info icon & intro sheet — verify `flutter test test/features/summary/screens/summary_screen_test.dart` passes (covers IS-039, IS-040, SU-001, SU-002, SU-034, SU-035, SU-038, SU-039, SU-040, SU-041, SU-042)

## 2. Interactive 0–5 Weekly Trend Chart, Week Controls & Day Detail Panel

- [x] 2.1 [feat] Implement `MoodTrendCard` (`lib/features/summary/widgets/mood_trend_card.dart`) with inner **Week** `<` / date range / `>` bar (48dp buttons bounded to the selected month's Monday–Sunday weeks), 4 toggleable series chips (`Mood`, `Sleep`, `Movement`, `Eating`), custom `CustomPainter` 7-day `0–5` trend chart (ticks `5, 4, 3, 2, 1, 0`, Option A gaps on missing days, haloed dots, selected-day highlight band), full-column 48dp+ tap targets for `Mon`–`Sun`, all-off prompt, empty-week state (inside a non-empty month), and inline `SelectedDayPanel` showing real logged values or `No data logged for this day.` (mockups: `f1`, `f3`) — verify `flutter analyze` passes
- [x] 2.2 [test] Add widget tests in `test/features/summary/widgets/mood_trend_card_test.dart` covering week stepping & month bounds, cross-month/year labels, 48dp week targets, series chip toggling (hide, re-enable, all off), tapping logged/partial/unlogged days, switching selected day, tapping again to deselect, clearing selection on week change, and empty week inside a non-empty month — verify `flutter test test/features/summary/widgets/mood_trend_card_test.dart` passes (covers SU-003, SU-004, SU-005, SU-006, SU-007, SU-008, SU-009, SU-016, SU-017, SU-018, SU-019, SU-020, SU-021, SU-022, SU-023, SU-024, SU-025, SU-026, SU-027, SU-043, SU-044)

## 3. Monthly Averages & Counts Horizontal Bar Cards

- [x] 3.1 [feat] Implement `MetricBreakdownCard` (`lib/features/summary/widgets/metric_breakdown_card.dart`) and wire all four month-scoped cards (Mood `0–5` with emojis and names, Sleep `1–3` with hour range subtitles, Movement `1–3`, Eating `1–3`, bars proportional to each metric's logged days) into `SummaryScreen` below `MoodTrendCard` (mockups: `f1`, `f2`) — verify `flutter analyze` passes
- [x] 3.2 [test] Add widget tests in `test/features/summary/widgets/metric_breakdown_card_test.dart` and integration tests in `test/features/summary/screens/summary_screen_test.dart` verifying monthly counts, 2-decimal averages (`0–5` Mood, `1–3` Basics), em-dash for unlogged metrics, high-to-low ordering, and live updates when Diary/Daily basics change in an in-memory database — verify `flutter test test/features/summary/ test/theme/` passes (covers SU-028, SU-029, SU-030, SU-031, SU-032, SU-033, SU-036, SU-037)

## Workflow follow-up

- Delete the throwaway mockup script `test/mockups/summary-mood_mockup.dart` after UI tasks are implemented (keep `openspec/changes/summary-mood/mockup.html` and `openspec/changes/summary-mood/frames/*.png`).
- Run `flutter analyze` and `flutter test` across the full suite before archiving.
- Run `/opsx-archive` once all tasks are complete (which triggers post-archive `/domain-expert` and `/architect` sync checks).

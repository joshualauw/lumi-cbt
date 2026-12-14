# Tasks

## 1. Live Sleep Timer on Diary & Manual Time Pickers in Daily Basics

- [x] 1.1 [feat] Add `sleepTimerStartedAtProvider` (watching `sleep_timer_started_at` in `AppSettingsDao`) and timer actions in `lib/features/diary/providers/diary_providers.dart` — verify `flutter analyze` passes
- [x] 1.2 [feat] Create `lib/features/diary/widgets/sleep_timer_bar.dart` (`Start sleep` idle, `Sleeping since HH:mm` + `Wake up` + `Cancel` active, `48dp+` targets) and place it at the top of `lib/features/diary/screens/diary_screen.dart` above `MonthCalendar`, saving Wake up onto today's log while preserving existing Movement/Eating/notes (mockups: `f1`) — verify `flutter analyze` passes
- [x] 1.3 [feat] Simplify `lib/features/diary/widgets/sleep_tracker.dart` and `lib/features/diary/screens/daily_basics_screen.dart` to manual `Bedtime` / `Wake up` time-picker tiles + `Clear` (`48dp+` targets) without live timer buttons (mockups: `f2`) — verify `flutter analyze` passes
- [x] 1.4 [test] Add `test/features/diary/widgets/sleep_timer_bar_test.dart` and update `test/features/diary/widgets/sleep_tracker_test.dart` and `test/features/diary/screens/daily_basics_screen_test.dart` covering Start sleep, Cancel, Wake up onto today across midnight, persistence across rebuild, manual Bedtime/Wake up pickers, Clear, and 48dp touch targets — verify `flutter test test/features/diary/` passes (covers BA-017, BA-019, BA-029, BA-030, BA-031, BA-033, BA-034, BA-035, BA-036, BA-037)

## Workflow follow-up

- Delete the throwaway mockup script `test/mockups/sleep-timer_mockup.dart` after UI tasks are implemented (keep `openspec/changes/sleep-timer/mockup.html` and `openspec/changes/sleep-timer/frames/*.png`).
- Run `flutter analyze` and `flutter test` across the full suite before archiving.
- Run `/opsx-archive` once all tasks are complete (which triggers post-archive `/domain-expert` check for `GLOSSARY.md`).

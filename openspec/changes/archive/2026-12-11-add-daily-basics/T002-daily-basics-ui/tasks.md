# Tasks

## 1. Daily Basics Card on Diary

- [x] 1.1 [feat] Create `DailyBasicsCard` (`lib/features/diary/widgets/daily_basics_card.dart`) with empty state ("Nothing logged for this day." + "Log daily basics"), filled/partial state (Sleep, Movement, Eating rows with pills, notes, muted "Not logged" placeholders for unset items, edit and delete icon buttons), and delete confirmation ("Delete daily basics?"), and place it in `DiaryScreen` between `DayPanel` and `ExposuresCard`; verify `flutter analyze` passes
- [x] 1.2 [test] Add widget tests in `test/features/diary/widgets/daily_basics_card_test.dart` and `test/features/diary/screens/diary_screen_test.dart` covering card placement, empty state, full and partial muted states, note-only display, independent display without a diary entry, day switching, and delete confirmation flow; verify `flutter test` passes (covers BA-001, BA-002, BA-003, BA-004, BA-005, BA-006, BA-007, BA-025, BA-026, BA-027, BA-028)

## 2. Daily Basics Form Screen and Route

- [x] 2.1 [feat] Create `SleepSlider` (`lib/features/diary/widgets/sleep_slider.dart`) for 1.0–12.0 hours in 0.5-hour steps with an unset "Not set" state and a "Clear" button once set; verify `flutter analyze` passes
- [x] 2.2 [feat] Create `DailyBasicsScreen` (`lib/features/diary/screens/daily_basics_screen.dart`) with date header, `SleepSlider` + optional note, Movement `ChoiceBoxes` (`None`, `Light`, `Active`, tap-to-clear) + optional note, Eating `ChoiceBoxes` (`Bad`, `Okay`, `Good`, tap-to-clear) + optional note, full-width `Save` button, and register `/diary/:day/basics` in `lib/app/router.dart`; verify `flutter analyze` passes
- [x] 2.3 [test] Add widget tests in `test/features/diary/screens/daily_basics_screen_test.dart` covering blank/edit loading, partial/full/note-only/whitespace saves, past-day saving, leave without saving, clearing all fields on edit, sleep half-hour stepping and Clear, Movement/Eating choices and tap-to-clear, and accessibility (touch targets, semantic states, visible labels); verify `flutter test` passes (covers BA-008, BA-009, BA-010, BA-011, BA-012, BA-013, BA-014, BA-015, BA-016, BA-017, BA-018, BA-019, BA-020, BA-021, BA-022, BA-029, BA-030, BA-031)

## 3. Verification

- [x] 3.1 [test] Run `flutter analyze` and full `flutter test` (including `test/theme/` guard tests) and verify zero issues and all tests pass (covers BA-001, BA-029)

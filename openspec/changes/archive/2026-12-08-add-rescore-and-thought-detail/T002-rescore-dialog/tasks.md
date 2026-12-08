# Tasks

Nothing is committed unless the user asks. Widget tests follow `ARCHITECTURE.md`: a real in-memory database through `tester.runAsync`, fixed fake time instead of `pumpAndSettle` while a spinner can show, unmount then pump before closing; start from `test/helpers/thoughts_test_app.dart`. Comments follow `AGENTS.md`.

## 1. Old-value marker

- [x] 1.1 [feat] Give `RatingPicker` an optional `previousValue` that paints a dot on the track through a small `RoundedRectSliderTrackShape` subclass and shows "Last rating: N" below the scale; capture passes none and looks as before; verify `flutter analyze` passes
- [x] 1.2 [test] Extend `test/features/thoughts/widgets/rating_picker_test.dart`: with a previous value the custom track shape carries it and "Last rating: 7" is shown, it stays after the slider moves, and without one neither appears; verify tests pass (covers RE-003)

## 2. Rescore dialog

- [x] 2.1 [feat] Add `showRescoreDialog(context, thought:)` in `lib/features/thoughts/widgets/rescore_dialog.dart`: title, anxious thought, question, slider at the latest rating with the marker, Cancel, and Save disabled while the value equals the latest rating; Save calls `addRating` and returns true, Cancel and dismissing return false; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/thoughts/widgets/rescore_dialog_test.dart`: content, starting value, marker text after moving, Save disabled at the same value, enabled after a change, disabled again when moved back, Save adds the rating and returns true, Cancel adds nothing and returns false; verify tests pass (covers RE-001, RE-002, RE-003, RE-004, RE-005, RE-006, RE-007, RE-008)

## 3. Card menu

- [x] 3.1 [feat] Make the card menu's Rescore open `showRescoreDialog` for that thought in `ThoughtsScreen`; verify `flutter analyze` passes
- [x] 3.2 [test] Update `thought_card_menu_test.dart`: replace the "Rescore does nothing" test with one where Rescore opens the dialog, a changed value is saved, the list stays open and the card shows the new rating; verify tests pass (covers TL-025)

## 4. Whole suite

- [x] 4.1 [test] Run the whole suite and the analyzer; fix anything the picker change broke in capture; verify `flutter test` and `flutter analyze` pass (covers TC-006, TC-016, TC-017 still holding)

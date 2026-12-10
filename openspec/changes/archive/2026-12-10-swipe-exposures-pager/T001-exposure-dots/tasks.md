# Tasks

## 1. The window rule

- [x] 1.1 [feat] Add `lib/features/exposures/logic/dot_window.dart` with `DotWindow.of(total, current, {maxDots = 7})` giving `start`, `count`, `smallFirst` and `smallLast`, numbered from the oldest; verify `flutter analyze` is clean
- [x] 1.2 [test] Rule tests in `test/features/exposures/logic/dot_window_test.dart`: three and seven exposures show every dot with none small, eight on the newest gives start 1 with only the left end small, twelve on the sixth from the oldest gives start 2 with both ends small, twelve on the oldest gives start 0 with only the right end small, and the window moves by one when the current moves by one; verify the tests pass (covers EH-024, EH-025, EH-026, EH-027, EH-028, EH-029)

## 2. The dots widget

- [x] 2.1 [feat] Add `lib/features/exposures/widgets/windowed_dots.dart` to the mockup's dot frames: a centered row of 40 x 48 slots with an 8 dot in the outline colour, a 10 dot in primary for the current and a 5 dot for a small edge, nothing for one or no exposure, the row excluded from semantics, and `onSelected(index)` from the oldest on a tap; verify by rendering it with a few totals
- [x] 2.2 [test] Widget tests in `test/features/exposures/widgets/windowed_dots_test.dart`: no dots for one exposure, the right number of slots for three, seven and twelve, the current dot larger and primary, small edge dots, a tap on a slot and on a small slot calls `onSelected` with the right index, each slot at least 48 high and 40 wide, and the dots are not in the semantics tree; verify the tests pass (covers EH-023, EH-030, EH-031, EH-032, EH-033)

# Tasks

Scenario codes come from the `thought-list` spec (TL-009, TL-010) and the `thought-capture` spec (TC-012, TC-013). Nothing is committed unless the user asks.

## 1. Detail layout

- [x] 1.1 [feat] In `lib/features/thoughts/screens/thought_detail_screen.dart` stack the buttons, centered: Edit (filled) above Delete (outlined, error colored), both the same width (the longer label plus the button's padding, and at least half the content width) and 48 high, not full width, with `Spacing.xxl` between the last detail and Edit and `Spacing.lg` between the buttons; verify `flutter analyze` passes
- [x] 1.2 [feat] Enlarge the detail text relative to the default theme: labels `titleSmall`, values `titleLarge`; the button labels use the default button text (remove the `titleMedium` override); verify `flutter analyze` passes
- [x] 1.3 [test] Update `test/features/thoughts/screens/thought_detail_test.dart`: Edit is above Delete, both have the same width, are narrower than the detail's content width and centered, are 48 high, the gap above Edit is larger than the gap between two details, and the gap between the buttons is non-zero; verify tests pass (covers TL-009)
- [x] 1.4 [test] Extend it: the value text style is larger than the same theme's body style and the button label size equals the theme's default button label size; verify tests pass (covers TL-009); the existing open, back, delete and cancel tests still pass (covers TL-010, TC-012, TC-013)

## 2. Integration

- [x] 2.1 [test] Run `flutter analyze`, `flutter test` and `flutter build apk --debug` together; verify all three finish with no errors (looking at it on the user's device or emulator is the user's own manual test)

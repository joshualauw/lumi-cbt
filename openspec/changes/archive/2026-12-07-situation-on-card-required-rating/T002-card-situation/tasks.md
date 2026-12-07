# Tasks

Scenario codes come from the `thought-list` spec and the TL-001 / TL-012 wording in this change's delta (`specs/thought-list/spec.md`). TL-011 is retired and not reused. Nothing is committed unless the user asks.

## 1. Thought card

- [x] 1.1 [feat] In `lib/features/thoughts/widgets/thought_row.dart` add the situation as the first line of the card: `bodyMedium`, `onSurfaceVariant`, one line with an ellipsis, a `Spacing.xs` space above the thought; the thought stays `bodyLarge` (two lines); the rating line and date are unchanged; the semantics label starts with the situation; verify `flutter analyze` passes
- [x] 1.2 [test] Update `test/features/thoughts/screens/thoughts_list_test.dart`: a row shows the situation, anxious thought, rating, and date and time (covers TL-001); the situation is above the thought, uses `onSurfaceVariant` while the thought does not, and is smaller (covers TL-012); replace the "situation is not on the row" test, keep the order, long text, latest rating and gap tests (covers TL-002, TL-003, TL-004); verify tests pass

## 2. Integration

- [x] 2.1 [test] Run `flutter analyze`, `flutter test` and `flutter build apk --debug` together after both tickets; verify all three finish with no errors (looking at it on the user's device or emulator is the user's own manual test)

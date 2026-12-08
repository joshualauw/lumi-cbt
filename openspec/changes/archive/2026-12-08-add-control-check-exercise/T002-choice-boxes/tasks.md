# Tasks

## 1. The shared widget

- [x] 1.1 [refactor] Move the box drawing from `PriorityPicker` into `ChoiceBoxes<T>` in `lib/shared/choice_boxes.dart` and make `PriorityPicker` build it; verify `flutter analyze` is clean and the existing priority picker tests pass unchanged (covers TC-033, TC-035, TC-036, TC-037)
- [x] 1.2 [test] Test `ChoiceBoxes` on its own with a non-priority option type: labels, none chosen at first, one chosen at a time, 48dp height, selected semantics (covers TC-033, TC-035, TC-036, TC-037)

# Tasks

Scenario codes come from the `thought-capture` spec and the TC-016 / TC-017 scenarios in this change's delta (`specs/thought-capture/spec.md`). TC-015 is retired and not reused. Nothing is committed unless the user asks.

## 1. Input rules

- [x] 1.1 [feat] In `lib/features/thoughts/logic/thought_input.dart` make `validateNewThought` take `int? rating`: `null` fails on the rating field with `ratingRequiredMessage` ("Choose a rating"), an out-of-range value keeps `ratingInvalidMessage`; verify `flutter analyze` passes
- [x] 1.2 [test] Update `test/features/thoughts/logic/thought_input_test.dart`: a null rating fails on the rating field only, 0 and 10 pass, values outside 0 to 10 fail; verify tests pass (covers TC-016)

## 2. Rating picker

- [x] 2.1 [feat] Make `RatingPicker` in `lib/features/thoughts/widgets/rating_picker.dart` take `int? value` and drop `RatingPicker.initial`: unset shows the slider at the middle in a muted look with no value bubble, a short hint "Move the slider to choose a rating", and the semantic value "Not chosen yet"; a change or a tap on the thumb chooses a whole number; chosen shows the normal look; verify `flutter analyze` passes
- [x] 2.2 [test] Update `test/features/thoughts/widgets/rating_picker_test.dart`: unset shows the hint and no chosen value, dragging to either end chooses 0 or 10, tapping the thumb without moving chooses 5, once chosen the hint is gone and the end labels stay; verify tests pass (covers TC-006, TC-017)

## 3. Capture form

- [x] 3.1 [feat] In `lib/features/thoughts/widgets/thought_form.dart` start the create form with no rating (`int? _rating`): Save without one shows "Choose a rating" under the picker and submits nothing, choosing a rating clears the error; edit mode is unchanged; verify `flutter analyze` passes
- [x] 3.2 [test] Update `test/features/thoughts/widgets/thought_form_test.dart`: create submits only after a rating is chosen and then with that rating, Save without a rating shows the error and submits nothing, edit still shows no slider; verify tests pass (covers TC-001, TC-016)
- [x] 3.3 [test] Update `test/features/thoughts/screens/capture_thought_test.dart`: remove the default-5 test; the form opens with no rating chosen, saving without a rating shows the error and stores nothing, choosing a rating then saving stores it; the other capture tests choose a rating before saving; verify tests pass (covers TC-001, TC-002, TC-003, TC-006, TC-007, TC-016, TC-017)

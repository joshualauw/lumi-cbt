# Tasks

Nothing is committed unless the user asks. Widget tests follow the same rules as T001. The ET scenarios use Detective's catalog entry, the only exercise today; a saved Detective is made with `ExerciseRecordsDao.saveRecord` where a thought needs the Done mark.

## 1. Reusable form body

- [x] 1.1 [refactor] Extract `ThoughtFormBody` (controllers, errors, rating, save logic, the fields, the rating slider in create mode and the Save button; an optional `onSavingChanged`) into `lib/features/thoughts/widgets/thought_form_body.dart`, and make `ThoughtForm` the `Scaffold`, app bar and scroll view around it with the same constructors and the trash icon still disabled while saving; verify `flutter analyze` passes and `thought_form_test.dart`, `capture_thought_test.dart` and `edit_thought_test.dart` pass unchanged

## 2. Create a thought in the picker

- [x] 2.1 [feat] In `ExercisePickScreen` add the "Create new thought" `TextButton.icon` below the dropdown that reveals a fresh `ThoughtFormBody` in place and reads Cancel while open (Cancel hides it and discards typing), a create handler that saves with `createThought`, pushes `exercise.formRoute(id)` and hides the form when the user comes back, and the empty case (no dropdown, no Cancel, form open); put it all in one scroll view; verify `flutter analyze` passes
- [x] 2.2 [test] Add `test/features/exercises/screens/exercise_pick_create_test.dart`: the button is below the dropdown, choosing it shows the fields, rating slider and Save with the dropdown still there and the button reading Cancel, Cancel hides the form and saves nothing, a valid save stores the thought with its first rating, shows it in the Thoughts list and opens the exercise form, a missing situation, anxious thought or rating shows the capture errors and saves nothing, going back shows the picker with the form hidden and the new thought listed without Done, and with no thoughts the form is open with no dropdown and no Cancel until a first thought is saved and the dropdown lists it; verify tests pass (covers ET-008, ET-009, ET-010, ET-011, ET-012, ET-013, ET-014, ET-015, TC-023, TC-024)

## 3. Intro page

- [x] 3.1 [feat] In `ExerciseIntroScreen` remove the thoughts watch, the "capture a thought first" message, its capture button and `needAThoughtMessage`, so Start is always shown and opens the picker; verify `flutter analyze` passes
- [x] 3.2 [test] Update `exercise_intro_test.dart`: the intro names the three parts and shows Start, Start opens the picker, leaving shows the cards, and with no thoughts Start is still shown and opens the picker; remove the message, capture button and "thought saved" tests; verify tests pass (covers EL-004, EL-005, EL-006, EL-011)

## 4. Whole suite

- [x] 4.1 [test] Run the whole suite and the analyzer, including `test/app/detective_journey_test.dart`; fix anything the changes broke; verify `flutter test` and `flutter analyze` pass (covers ET-003, EL-005 still holding)

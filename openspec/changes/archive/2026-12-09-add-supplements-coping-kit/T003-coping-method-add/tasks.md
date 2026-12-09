# Tasks

## 1. Input and dialog

- [x] 1.1 [feat] Create `features/supplements/logic/coping_method_input.dart` with `CopingMethodInput` and `copingMethodNameError`; verify `flutter analyze` is clean
- [x] 1.2 [test] Add `test/features/supplements/logic/coping_method_input_test.dart`: an empty name and a spaces-only name give the message Name your coping method, a real name gives none, and text is trimmed; verify the tests pass (covers CK-014, CK-015, CK-018)
- [x] 1.3 [feat] Create `widgets/coping_method_dialog.dart` as in the design, matching the mockup frames "Add coping method dialog" and the error state; verify `flutter analyze` is clean

## 2. Add flow

- [x] 2.1 [feat] Add the Add coping method floating button to `coping_kit_screen.dart`, open the dialog and save a result through `addItem`, with bottom padding under the list; verify the tests in 2.2 pass
- [x] 2.2 [test] Add widget tests under `test/features/supplements/`: the button is at the bottom right and named Add coping method, it opens a dialog titled Add coping method with the fields Coping method and Details and Cancel and Save, saving a name and details closes the dialog and shows the method at the top, a name only saves with no details, an empty or spaces-only name shows the message under the field and saves nothing, typing clears the message, Cancel, tapping outside and Back save nothing, and text is saved trimmed; verify the tests pass (covers CK-008, CK-009, CK-010, CK-011, CK-012, CK-013, CK-014, CK-015, CK-016, CK-017, CK-018, CK-031, CK-032)
- [x] 2.3 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all four tickets are done; GLOSSARY.md and ARCHITECTURE.md are updated at archive through `/domain-expert` and `/architect`, never by a task.

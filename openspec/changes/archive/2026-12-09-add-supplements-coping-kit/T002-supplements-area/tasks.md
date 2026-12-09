# Tasks

## 1. Shared widgets

- [x] 1.1 [refactor] Create `lib/shared/catalog_card.dart` from `ExerciseCard` and make `ExerciseCard` use it with the same look and spoken label; verify `flutter analyze` is clean and the existing Exercises list tests still pass
- [x] 1.2 [refactor] Create `lib/shared/intro_page.dart` from `ExerciseIntroScreen` and make the exercise intro use it with its numbered parts, "You will write down" and "Start"; verify `flutter analyze` is clean and the existing exercise intro tests still pass
- [x] 1.3 [test] Add widget tests under `test/shared/` for the card (icon, title, hint, chevron, one button of at least 48, spoken as title then hint, tap calls back) and the intro page (icon, about text, section with numbered or plain lines, full-width button); verify the tests pass (covers SL-004, SL-006, SL-007, SL-012)

## 2. Supplements area

- [x] 2.1 [feat] Create `features/supplements/logic/supplement_keys.dart`, `widgets/supplement_catalog.dart` with the Coping kit entry and `providers/supplement_providers.dart` with the DAO and `copingMethodsProvider`; verify `flutter analyze` is clean
- [x] 2.2 [feat] Create `screens/supplements_screen.dart` (title bar Supplements and a card per catalog entry, tapping opens its intro) and `screens/supplement_intro_screen.dart` using the shared intro with the Coping kit text, "You will keep" and Open, matching the mockup frames "Supplements list" and "Coping kit intro"; verify `flutter analyze` is clean
- [x] 2.3 [feat] In `router.dart` add the Supplements branch before Settings and the intro and open routes per catalog entry, and in `app_shell.dart` add the Supplements destination between Exercises and Settings; verify `flutter analyze` is clean
- [x] 2.4 [test] Update `test/app/app_shell_test.dart` and add tests under `test/features/supplements/screens/`: the bar lists Thoughts, Exercises, Supplements and Settings in order, tapping Supplements shows the area with it selected, Settings is now the fourth item, the list has the title and the Coping kit card with its icon, name, hint and chevron, tapping the card opens the intro, the intro shows its content and Open, and it is shown again on a second visit even when methods exist; verify the tests pass (covers AN-001, AN-009, AN-010, SL-001, SL-002, SL-003, SL-005, SL-008, SL-009, SL-010, SL-011)

## 3. Coping kit screen

- [x] 3.1 [feat] Create `widgets/coping_method_card.dart` (name in `titleMedium`, details in `bodyMedium` only when present, nothing truncated, one spoken node) and `screens/coping_kit_screen.dart` (title and back arrow, nothing while loading, the empty message, otherwise the cards newest first), matching the mockup frames "Coping kit with no methods" and "Coping kit with methods"; verify `flutter analyze` is clean
- [x] 3.2 [test] Add tests under `test/features/supplements/`: methods are listed newest first, a card shows name above details, long details of more than ten lines and a long name are shown in full with no ellipsis, a method with no details shows only its name, the empty message shows with no methods and goes when one is added to the database, and the card is read as name then details; verify the tests pass (covers CK-001, CK-002, CK-003, CK-004, CK-005, CK-006, CK-007, CK-009, CK-033)
- [x] 3.3 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- At archive, edit the Purpose in `openspec/specs/app-navigation/spec.md` by hand: it says three top-level areas.
- Archive the change once all four tickets are done; GLOSSARY.md and ARCHITECTURE.md are updated at archive through `/domain-expert` and `/architect`, never by a task.

# Tasks

## 1. Provider and cards

- [x] 1.1 [feat] In `exercise_providers.dart` make `ThoughtExercise.doneness` nullable and have `thoughtExercisesProvider` emit one entry per `exerciseCatalog` exercise in catalog order, with null doneness when there is no record; verify `flutter analyze` is clean
- [x] 1.2 [test] Update the provider tests under `test/features/exercises/providers/`: every exercise is listed in catalog order, null doneness without a record, a doneness for a record saved with nothing filled, and the entry changes when a record is saved or deleted; verify the tests pass (covers TD-041, TD-042, TD-067)
- [x] 1.3 [feat] In `thought_exercise_card.dart` accept a nullable doneness: when null draw the header with the muted icon circle (`surfaceContainerHigh` with a toned glyph), the name, and "Not yet attempted" on its own row below the name, no part lines, matching the mockup frames "Same exercise, two states" and "Thought detail with a mix"; verify `flutter analyze` is clean
- [x] 1.4 [feat] Give the unattempted card the semantics `<name>, not yet attempted` as one button of at least 48 high; verify the semantics test in 1.6 passes
- [x] 1.5 [feat] In `thought_exercises_section.dart` remove the empty-list early return so the title and a card per exercise always show once data has loaded, still nothing while loading or on an error; verify the tests in 1.6 pass
- [x] 1.6 [test] Update the widget tests under `test/features/exercises/widgets/thought_exercises/`: a card per exercise in catalog order with the title for a thought with no record, an unattempted card showing the name and Not yet attempted with no count and no part line, its muted icon differing from a record card's, a record saved with nothing filled still reading 0/n done with part lines, the spoken label of an unattempted card, the card being one button at least 48 high, and a card changing from Not yet attempted to its doneness after a save; verify the tests pass (covers TD-040, TD-041, TD-043, TD-047, TD-056, TD-061, TD-062, TD-063, TD-064, TD-065, TD-067)

## 2. Thought detail

- [x] 2.1 [test] Update `test/features/thoughts/screens/` detail tests: the section appears below the belief rating card with all four cards for a thought with no record; tapping an unattempted card opens its form with nothing filled; Back returns to the detail; deleting a record from the form returns to the detail with that card reading Not yet attempted; verify the tests pass (covers TD-043, TD-058, TD-059, TD-066)
- [x] 2.2 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass and the existing detail scenarios (TD-001, TD-005, TD-007, TD-016, TD-019, TD-057) still pass (covers TD-001, TD-005, TD-007, TD-016, TD-019, TD-057)

## Workflow follow-up

- Archive the change once the ticket is done. No GLOSSARY.md or ARCHITECTURE.md change is expected; confirm at archive.

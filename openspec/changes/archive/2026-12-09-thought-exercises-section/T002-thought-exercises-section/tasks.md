# Tasks

## 1. Card and section widgets

- [x] 1.1 [feat] Create `lib/features/exercises/widgets/thought_exercises/thought_exercise_card.dart`: an outlined card with the tonal icon circle, the exercise name and `m/n done` on one header line, and under it one row per part whose state is not not-applicable, a filled primary-green `Icons.check_circle` for a filled part and an outlined `Icons.check_circle_outline` in primary blended 70% over the surface for a missing part, matching the mockup frames "Thought detail with the Exercises section" and "Part lines"; verify `flutter analyze` is clean
- [x] 1.2 [feat] In the same card add the semantics: the card is one button of at least 48 high labelled `<name>, <done> of <total> done`, each part row reads `<label>, filled` or `<label>, missing`; verify the semantics assertions in 1.4 pass
- [x] 1.3 [feat] Create `thought_exercises_section.dart`: watches `thoughtExercisesProvider(thoughtId)`, renders nothing while loading, on an error or for an empty list (so no title shows), otherwise the title "Exercises" and a card per exercise whose tap pushes `exercise.formRoute(thoughtId)`; verify the tests in 1.4 pass
- [x] 1.4 [test] Add widget tests under `test/features/exercises/widgets/thought_exercises/`: the title and one card per saved record in catalog order, nothing for exercises without a record, nothing at all for a thought with no record, the title reads Exercises, the header icon name and count, the part lines in order with their labels, filled and missing icons differing in shape and colour, a not-applicable part not listed, the spoken labels of a card and of a missing part, the card being one button at least 48 high, and the card showing a new doneness after a save; verify the tests pass (covers TD-040, TD-041, TD-042, TD-043, TD-044, TD-045, TD-046, TD-048, TD-049, TD-050, TD-051, TD-052, TD-053, TD-054, TD-055, TD-056, TD-060, TD-061)

## 2. Thought detail

- [x] 2.1 [feat] In `thought_detail_screen.dart` show the section below the belief rating card with `Spacing.xl` above it; verify the tests in 2.2 pass
- [x] 2.2 [test] Update `test/features/thoughts/screens/` detail tests: the section appears below the belief rating card for a thought with a record and is absent for one without; tapping a card opens the exercise's form with the saved answers; Back returns to the detail; deleting the record from the form returns to the detail without that card; verify the tests pass (covers TD-040, TD-043, TD-057, TD-058, TD-059)
- [x] 2.3 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass and the existing detail scenarios (TD-001, TD-005, TD-007, TD-016, TD-019) still pass (covers TD-001, TD-005, TD-007, TD-016, TD-019)

## Workflow follow-up

- Archive the change once both tickets are done. No GLOSSARY.md or ARCHITECTURE.md change is expected; confirm at archive.

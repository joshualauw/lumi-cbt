# Tasks

## 1. Not yet attempted widgets

- [x] 1.1 [feat] Create `lib/features/exercises/widgets/thought_exercises/not_yet_attempted_row.dart`: a 48-high button with the muted 32px icon circle and the exercise name only, tapping pushes `exercise.formRoute(thoughtId)`, spoken as `<name>, not yet attempted`, matching the mockup frame "After tapping the header"; verify `flutter analyze` is clean
- [x] 1.2 [feat] Create `not_yet_attempted_section.dart`: a collapsed-by-default section with its own open flag, titled `Not yet attempted (n)` with no stored state, listing the rows in app order, with the header announced as `Not yet attempted, n exercises, collapsed|expanded` and at least 48 high; verify the tests in 1.4 pass
- [x] 1.3 [refactor] In `thought_exercise_card.dart` make `doneness` non-null again and delete the no-record variant (muted avatar, "Not yet attempted" line, null semantics label); verify `flutter analyze` is clean and the card tests still pass
- [x] 1.4 [test] Add widget tests under `test/features/exercises/widgets/thought_exercises/` for the section and row: collapsed at first with no name listed, the count in the title, opening lists the rows in app order and tapping the header again hides them, a row showing only a muted icon and the name with no count, part line or Not yet attempted text, the muted icon differing from a card's, the spoken header in both states and the spoken row, the header and rows at least 48 high; verify the tests pass (covers TD-068, TD-071, TD-072, TD-074, TD-075, TD-076, TD-077, TD-078, TD-079)

## 2. Section split and detail screen

- [x] 2.1 [feat] In `thought_exercises_section.dart` split the provider's list into exercises with and without a record: the Exercises title and cards only for the first (hidden when empty), then the Not yet attempted section for the second (hidden when empty), nothing while loading or on error; verify the tests in 2.2 pass
- [x] 2.2 [test] Update `test/features/exercises/widgets/thought_exercises/thought_exercises_section_test.dart`: only exercises with a record get a card and in app order, no Exercises title for a thought with no record while the section still shows Not yet attempted (4), the section hidden when every exercise has a record, a record saved with nothing filled still a 0/n done card, and an exercise moving between the two sections after a save; verify the tests pass (covers TD-040, TD-041, TD-042, TD-043, TD-044, TD-045, TD-047, TD-060, TD-061, TD-069, TD-070, TD-073)
- [x] 2.3 [test] Update `test/features/thoughts/screens/thought_detail_test.dart`: the Exercises section sits below the belief rating card and Not yet attempted sits below it; tapping a row opens its form empty and Back returns; deleting a record from a form returns to the detail with that exercise listed under Not yet attempted; the section starts collapsed again when the thought is reopened; verify the tests pass (covers TD-040, TD-059, TD-068, TD-073, TD-080, TD-081)
- [x] 2.4 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass and the existing detail scenarios (TD-001, TD-005, TD-007, TD-016, TD-019, TD-057, TD-058) still pass (covers TD-001, TD-005, TD-007, TD-016, TD-019, TD-057, TD-058)

## Workflow follow-up

- Archive the change once the ticket is done. No GLOSSARY.md or ARCHITECTURE.md change is expected; confirm at archive.

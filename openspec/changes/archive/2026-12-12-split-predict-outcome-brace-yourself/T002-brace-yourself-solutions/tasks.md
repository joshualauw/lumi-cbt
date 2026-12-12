# Tasks

<!-- Tags: feat | fix | test | refactor. [test] tasks end with "(covers XX-001, ...)". Land tests in each group. -->

## 1. Brace Yourself Solutions Model and 2-Part Doneness

- [x] 1.1 [feat] Update `lib/features/exercises/logic/brace_yourself_answers.dart` (`BraceSolution`, `BraceYourselfAnswers` with `action` and `solutions`, `cleanBraceYourself` dropping all-blank solutions) and `lib/features/exercises/logic/doneness/brace_yourself_parts.dart` (2 parts: `What you will do`, `Possible solutions`) — verify `flutter analyze` passes
- [x] 1.2 [test] Update `test/features/exercises/logic/brace_yourself_answers_test.dart` and `test/features/exercises/logic/doneness/brace_yourself_parts_test.dart` covering solution trimming, partial solutions, blank solution pruning, and 2-part doneness; verify tests pass (covers BY-005, BY-006, BY-007, BY-008, BY-032, ED-004, ED-032, ED-033, ED-034)

## 2. Solution List Field, Brace Yourself Screens, and Verification

- [x] 2.1 [feat] Create `lib/features/exercises/widgets/solution_list_field.dart` and update `lib/features/exercises/screens/brace_yourself_form_screen.dart` (matching mockup frame `f4`), `lib/features/exercises/screens/brace_yourself_screen.dart` (matching mockup frame `f5`), and `braceYourselfExercise.about` in `lib/features/exercises/widgets/exercise_catalog.dart`; delete throwaway `test/mockups/split-predict-outcome-brace-yourself_mockup.dart` — verify `flutter analyze` and `test/theme/` guard tests pass
- [x] 2.2 [test] Update `test/features/exercises/screens/brace_yourself_form_test.dart`, `test/features/exercises/screens/brace_yourself_view_test.dart`, `test/features/exercises/screens/brace_yourself_delete_test.dart`, `test/features/exercises/widgets/thought_exercises/thought_exercises_section_test.dart`, and `test/shared/intro_sheet_test.dart`, then run full `flutter test` suite; verify all tests pass (covers BY-001, BY-002, BY-003, BY-004, BY-009, BY-010, BY-011, BY-012, BY-013, BY-015, BY-016, BY-017, BY-018, BY-019, BY-020, BY-021, BY-022, BY-023, BY-024, BY-025, BY-026, BY-027, BY-028, BY-029, BY-030, BY-031, BY-033, IS-014)

## Workflow follow-up

- Run `/opsx-archive` to sync `brace-yourself-exercise`, `exercise-doneness`, `thought-detail`, `intro-sheet`, and `data-backup`, create the `predict-the-outcome-exercise` main spec, archive the change, and update `GLOSSARY.md` (`Exercises` table) via `/domain-expert`.

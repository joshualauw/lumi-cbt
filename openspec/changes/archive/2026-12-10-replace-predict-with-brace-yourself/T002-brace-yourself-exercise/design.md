---
status: done
depends_on: [T001]
---

# Design

## Context

Every exercise is an entry in `exerciseCatalog` (`lib/features/exercises/widgets/exercise_catalog.dart`): its key, slug, name, icon, parts and form builder. Routes, the intro page, the picker, doneness and the thought's Exercises section all read the catalog and the exercise's `ExerciseParts`. Predict and test is one such entry, with `PredictAndTestAnswers` (JSON in `exercise_records`), `predictAndTestParts`, `PredictAndTestFormScreen` and the `predictAndTestRecordProvider`. Detective is the closest model: text answers, `ExerciseFormLoader`, `ThoughtQuoteCard`, `DeleteIconButton` and `confirmAndDeleteExerciseRecord`. See proposal.md and the specs `brace-yourself-exercise`, `exercise-list`, `exercise-doneness` and `exercise-saved-sheet`.

## Goals / Non-Goals

**Goals:**
- Brace yourself takes Predict and test's place in the app, built the way the other exercises are, so no new mechanism is needed.
- Every trace of Predict and test is removed from code and tests.

**Non-Goals:**
- No change to the thought detail: Brace yourself appears in its Exercises section like any other exercise, through the catalog. No data migration (T001).
- No change to the shared form loader, saved sheet or delete helper.

## Decisions

- **Key and slug.** Key `brace_yourself`, slug `brace-yourself`, icon `Icons.shield_outlined` (EL-022), same fourth place in the catalog. `ExerciseKeys.predictAndTest` is deleted; the retired string lives in `retiredExerciseKeys` (T001).
- **Answers.** `BraceYourselfAnswers` in `logic/brace_yourself_answers.dart` with four strings, `action`, `worst`, `best` and `likely`, stored as JSON with those names, never renamed. `fromJson` is as forgiving as Detective's: a missing or malformed record reads as empty. `cleanBraceYourself` trims every text (BY-007, BY-008). Nothing is validated (BY-005).
- **Parts.** `logic/doneness/brace_yourself_parts.dart` with four always-applying parts in this order and with these labels: What you will do, The worst that could happen, The best that could happen, What is most likely. A part is filled when its text is not blank (ED-032 to ED-034). No conditional part, so the switch logic of Predict and test goes away.
- **Form.** `screens/brace_yourself_form_screen.dart` follows the Predict and test form's structure: loader, `ThoughtQuoteCard`, four titled multi-line fields from one private helper, a Save button of 48 high and a Delete icon only when a record is saved. The first question has a short hint under it, in the same muted small style as the old test-plan hint (BY-003). The field labels are the short words Action, Worst, Best and Most likely. Nothing else is on the form (BY-004).
- **Saved message and delete text.** Saved sheet message: "Now that you have braced yourself, how strongly do you believe this thought?" (ES-018). Delete confirmation title "Delete this Brace yourself?", text "Your answers are deleted. The thought stays. This cannot be undone." with the pick route `/exercises/brace-yourself/pick`.
- **Provider.** `braceYourselfRecordProvider` replaces `predictAndTestRecordProvider` in `exercise_providers.dart`; the doneness and thought-exercises providers need no change because they read the catalog.
- **Removal list.** Delete `predict_and_test_answers.dart`, `doneness/predict_and_test_parts.dart`, `predict_and_test_form_screen.dart` and the Predict and test tests (`predict_and_test_answers_test.dart`, `predict_and_test_parts_test.dart`, `predict_and_test_form_test.dart`, `predict_and_test_delete_test.dart`). In tests that mention it by name (`exercises_screen_test`, `exercise_intro_test`, `exercise_providers_test`, `thought_exercises_section_test`) rename to Brace yourself and adjust the part counts and labels.
- **Doneness shown (BY-014)** needs no code beyond the catalog entry: the picker reads doneness by key through `exerciseDonenessProvider`.
- **No deviation from ARCHITECTURE.md.** The exercise follows the feature folder rules.

## Risks / Trade-offs

- [Tests renamed in place can silently keep asserting the old four-part labels] → Each renamed test asserts the new labels from the spec rows (ED-004, EL-025), and `grep -ri predict lib test` must come back empty apart from the retired key list and its tests.
- [Old and new answers use different JSON names] → Irrelevant: T001 deletes old rows, and the new key never reads them.

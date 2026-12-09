---
status: done
depends_on: [T001]
---

# Design

## Context

`ThoughtDetailScreen` shows the quote card and the belief rating card in a padded `ListView` (`lib/features/thoughts/screens/thought_detail_screen.dart`). `ExerciseCard` in `exercises/widgets/` draws an exercise as an outlined card with a tonal icon circle. Exercise forms are routed at `exercise.formRoute(thoughtId)`, load the thought and its saved record themselves, and leave with `popOrGo`, so pushing a form from the detail returns to it. `exercises/widgets/` already holds 7 files (the "about 8" nesting line in ARCHITECTURE.md). See proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- An Exercises section on the detail with one card per exercise that has a record, each listing its applicable parts, matching the mockup.
- Tapping a card pushes the exercise's form for the thought.

**Non-Goals:**
- No change to the saved sheet or to any exercise form.
- No way to start an exercise without a record from here.
- No change to the picker.

## Decisions

- **Folder**: new `lib/features/exercises/widgets/thought_exercises/` with `thought_exercises_section.dart` and `thought_exercise_card.dart`. The thought detail screen imports the section. Rationale: the section is exercise knowledge shown on a thought's page, and `exercises/widgets/` is at its file limit, so it is nested. Exercises already import from thoughts (the form loader), so the detail screen is the only new link in the other direction, and it imports one widget.
- **Section**: watches `thoughtExercisesProvider(thoughtId)`. While loading or on error it renders nothing (the rest of the page must not flicker or fail), and for an empty list it renders nothing, so the title is hidden (TD-043). Otherwise it renders the title `Exercises` in `titleMedium` and the cards with `Spacing.lg` between them, below the belief rating card with `Spacing.xl` above.
- **Card**: an outlined card like `ExerciseCard`: tonal icon circle, name in `titleMedium`, `m/n done` right-aligned on the header line, and under it one row per part whose state is not `notApplicable`. A row is an icon (16 to 20 px) and the label in `bodyMedium`. Filled: `Icons.check_circle` in `colorScheme.primary`. Missing: `Icons.check_circle_outline` in a soft green made by blending `primary` 70% over the card surface, which the mockup shows reaches about 3:1 against the surface; a widget test asserts the two icons differ in shape (TD-053).
- **Semantics**: the whole card is one `Semantics(button: true)` with label `<name>, <done> of <total> done`; each part row is excluded from the button's children and carries `<label>, filled` or `<label>, missing` (TD-054, TD-055). The card has a minimum height of 48 (TD-056).
- **Navigation**: `context.push(exercise.formRoute(thought.id))`. Back and the form's Delete already `popOrGo`, which pops to the detail because the form was pushed. Alternative: `go`, rejected because it would drop the detail from the stack.
- **No deviation from ARCHITECTURE.md.** GLOSSARY.md is unchanged; the title avoids "history".

## Risks / Trade-offs

- [The soft green may fall short of 3:1 on some surfaces] → The state is also shown by icon shape and the screen-reader label; the blend ratio is a single constant that can be raised.
- [After saving, the sheet's dismissal still opens Exercises rather than the thought] → Out of scope and unchanged (ES-022); Go to thought on the sheet returns to the detail.
- [A long part label such as the Control check let-go wraps] → Rows wrap; the card grows.

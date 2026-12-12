---
status: done
depends_on: [T001]
---

# Design

## Context

See `proposal.md` and `specs/` for motivation and requirements, and `ARCHITECTURE.md` for project foundations.

After `T001`, `Predict the outcome` owns worst/best/likely outcomes and any legacy `brace_yourself` records have been split so `brace_yourself` holds `{"action": ..., "solutions": []}`. This ticket updates `Brace yourself` to remove the three outcome questions, add `Possible solutions` (with `Pros` and `Cons` per solution), and update doneness and tests.

## Goals / Non-Goals

**Goals:**
- Update `BraceYourselfAnswers` to store `action` and `solutions` (`List<BraceSolution>` with `solution`, `pros`, `cons`).
- Update `braceYourselfParts` to 2 parts (`What you will do`, `Possible solutions`).
- Add `SolutionListField` widget and update `BraceYourselfFormScreen` and `BraceYourselfScreen` to match the flow: `ThoughtQuoteCard` → `"What will you do if you are forced into this situation again?"` → `"Possible solutions"`.
- Update `braceYourselfExercise.about` in `exercise_catalog.dart` and update all `Brace yourself`, `Thought detail`, and `Intro sheet` tests.

**Non-Goals:**
- Auto-picking a "best" solution or scoring solutions.
- Nested dynamic bullet lists inside each solution's Pros/Cons.

## Decisions

1. **`BraceSolution` model & pruning rules (`lib/features/exercises/logic/brace_yourself_answers.dart`)**
   - Define `BraceSolution({this.solution = '', this.pros = '', this.cons = ''})` with `hasText` (`solution.trim().isNotEmpty || pros.trim().isNotEmpty || cons.trim().isNotEmpty`).
   - Update `BraceYourselfAnswers({this.action = '', this.solutions = const []})` with `toJson()` emitting `{"action": action, "solutions": [...]}` and `fromJson()` safely reading `action` and `solutions` (falling back to empty on malformed entries).
   - `cleanBraceYourself({required String action, required List<BraceSolution> solutions})` trims `action` and each solution's three fields, dropping any `BraceSolution` where all three trimmed strings are empty.

2. **2-part doneness (`lib/features/exercises/logic/doneness/brace_yourself_parts.dart`)**
   - Part 1: key `'action'`, label `'What you will do'`, filled when `action.trim().isNotEmpty`.
   - Part 2: key `'solutions'`, label `'Possible solutions'`, filled when `solutions.any((s) => s.hasText)`.

3. **`SolutionListField` & `BraceYourselfFormScreen` / `BraceYourselfScreen`**
   - Create `lib/features/exercises/widgets/solution_list_field.dart` (StatefulWidget matching `LineListField`'s lifecycle and `addPostFrameCallback` initial report):
     - Starts with one empty solution card when `initial` is empty.
     - Each solution card (`Card.outlined`) shows `"Solution N"` + a 48x48 `IconButton` (`Icons.close`, tooltip `'Remove solution N'`), followed by three multi-line `TextField`s (`labelText: 'Solution'`, `'Pros'`, `'Cons'`).
     - Below the cards, a `TextButton.icon` (`Icons.add`, label `'Add a solution'`) appends a new empty card.
   - *Alternative considered*: Separate `LineListField` instances for Pros and Cons inside each solution card. Rejected because nested add/remove lists make mobile editing noisy and tall; multi-line `Pros` and `Cons` fields inside each card keep each option scannable in one card.
   - On `BraceYourselfScreen`:
     - Show `ExerciseTextSection` for `"What will you do if you are forced into this situation again?"`.
     - Show `"Possible solutions"` heading; when `answers.solutions` is empty, show `ExerciseMutedEmpty('None written yet')`; otherwise show one `Card.outlined` per solution with `"Solution N"` heading, the solution text (or muted `'Not written yet'`), `"Pros"` (text or muted `'Not written yet'`), and `"Cons"` (text or muted `'Not written yet'`).

4. **No `ARCHITECTURE.md` deviation**
   - Follows existing exercise feature structure and Material 3 theme tokens (zero hard-coded colors).

## Risks / Trade-offs

- **Long forms with several solutions** → `SingleChildScrollView` with `ScrollViewKeyboardDismissBehavior.onDrag` already handles arbitrary scroll depth; each solution card stays compact with `minLines: 2` on fields.

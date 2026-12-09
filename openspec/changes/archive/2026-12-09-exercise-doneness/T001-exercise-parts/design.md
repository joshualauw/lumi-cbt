---
status: done
depends_on: []
---

# Design

## Context

Each exercise is one `const ExerciseInfo` in `lib/features/exercises/widgets/exercise_catalog.dart`, with a `parts` list of plain strings that only the intro screen reads. The answers of each exercise live as JSON text in `exercise_records.answers`, parsed by `XAnswers.fromJson`, which already turns missing or malformed data into empty answers. `logic/` already holds 8 files, so new files go in a subfolder (ARCHITECTURE.md, Structure). See proposal.md - Why.

## Goals / Non-Goals

**Goals:**
- One list of named parts per exercise, used by the intro page and by doneness.
- A pure-Dart `Doneness` value that says, per part, filled, missing or not applicable, and gives `done`, `total`, `isComplete` and `missing`.
- Predict and test's intro shows four parts.

**Non-Goals:**
- No screen shows part states or names for doneness (the picker, T003, reads the count only).
- No storage of doneness, no schema change.
- Form and validator changes (T002), the picker and providers (T003).

## Decisions

- **New folder `lib/features/exercises/logic/doneness/`**, holding `doneness.dart` (shared types) and one file per exercise: `detective_parts.dart`, `control_check_parts.dart`, `body_feelings_parts.dart`, `predict_and_test_parts.dart`. Rationale: `logic/` is at its 8-file mark; nesting by purpose is the rule. The answers classes stay where they are.
- **Shared types**: `enum PartState { filled, missing, notApplicable }`; `PartStatus` (key, label, state); `Doneness` (ordered `parts`; `done` = filled count; `total` = parts not `notApplicable`; `missing` = parts in state `missing`; `isComplete` = `total > 0 && done == total`).
- **Part definition is typed to its answers class**: `ExercisePart<A>` holds `key`, `label`, an `isFilled(A)` check and an optional `applies(A)` check (default true). `ExerciseParts<A>` holds the ordered list and the `A Function(String) parse` (the answers class's `fromJson`). Rationale: each check reads a real field of the typed answers, so the compiler catches a renamed field.
- **The catalog sees a non-generic view.** `ExerciseParts<A>` implements an abstract `ExercisePartList` with `labels` (for the intro) and `Doneness evaluate(String answersJson)`. `ExerciseInfo.parts` changes type from `List<String>` to `ExercisePartList`, so `strict-casts` and `strict-raw-types` stay satisfied and a new exercise cannot be added without defining its parts (required constructor argument).
- **Part definitions are top-level functions and const constructors where possible**, so `ExerciseInfo` entries stay `const`. If a closure is unavoidable, change the catalog entries from `const` to `final`; nothing depends on their constness.
- **Labels come from the existing intro text.** Control check, Body feelings and Detective keep their current strings. Predict and test gets a fourth part, "Whether your prediction was right", after "What happened". Intro screen reads `exercise.parts.labels`.
- **Part rules** (see exercise-doneness spec): blank means `trim().isEmpty`. Control check's let-go `applies` unless `control == ControlLevel.inControl` (no choice yet means it applies). Predict and test's "What happened" and "Whether your prediction was right" are filled only when `tested` is true, and all four always apply. Body feelings' "What it feels like" is filled when any chosen place has non-blank text.
- **Keys are stable once written**: `trueClues`, `disproveClues`, `statement`; `control`, `reason`, `letGo`; `places`, `feel`, `strength`; `plan`, `prediction`, `outcome`, `right`. They match the answers fields, and are never renamed (like `ExerciseKeys`).
- **`evaluate` takes non-null JSON.** A thought with no record has no doneness (ED-011); callers decide that before evaluating, so `evaluate` never has to guess.
- **No deviation from ARCHITECTURE.md.** GLOSSARY.md gets a new term, "Doneness", noted in the proposal Impact.

## Risks / Trade-offs

- [A part's check drifts from what the form saves] → Unit tests per exercise build answers through `toJson` and read them back through `evaluate`, so a renamed or reshaped field fails a test.
- [Part labels are now shared UI copy] → They stay short noun phrases that read on the intro page and in a "missing" list; reword in one place.
- [The longest label, let-go, wraps on the intro page] → It already did; unchanged.

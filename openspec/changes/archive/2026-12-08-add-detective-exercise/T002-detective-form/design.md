---
status: done
depends_on: [T001]
---

# Design

## Context

T001 provides stored records and a DAO. `lib/features/exercises/` has only a placeholder screen. Thoughts already use full-screen routes above the bottom bar, a `ThoughtForm` with plain Dart validators in `logic/`, and `popOrGo`. Behavior is in the `detective-exercise` spec; the flow to reach it (cards, intro) comes in T003, so this ticket is reachable by route only.

## Goals / Non-Goals

**Goals:**
- The thought picker, the Detective form, save and edit in place, and the bottom sheet.
- Answers and validation as pure Dart, so the rules are tested without widgets.

**Non-Goals:**
- No card, intro page or empty-thoughts message (T003).
- No Rescore, no showing the record on the thought screens.

## Decisions

- **Routes**, full-screen like the thought routes, in `lib/app/router.dart`: `/exercises/detective/pick` (picker) and `/exercises/detective/thought/:thoughtId` (form). The extra `thought/` segment keeps the id from clashing with `pick`. A bad id behaves like `ThoughtDetailScreen` does: when the thought is missing, leave with `popOrGo(context, '/exercises')`.
- **Answers** in `lib/features/exercises/logic/detective_answers.dart`: `DetectiveAnswers` with `trueClues`, `disproveClues`, `statement`; `toJson` and `fromJson` (malformed or empty text gives an empty answers object); `validateDetective` trims, drops blank clues and returns the cleaned answers or a message "Write a realistic thought" for the statement. The exercise key `detective` is a constant in `logic/exercise_keys.dart`.
- **Providers** in `lib/features/exercises/providers/exercise_providers.dart`: `exerciseRecordsDaoProvider`, `detectiveRecordProvider` (family by thought id, decodes to `DetectiveAnswers?`) and `detectiveDoneIdsProvider`.
- **Picker** `DetectivePickScreen` uses a Material 3 `DropdownMenu<int>` over `thoughtsProvider` (already newest first, so DE-001 needs no extra sort). Each entry's label widget shows the situation (muted, one line) above the anxious thought (up to two lines) and a "Detective done" mark when its id is in the done set. Selecting an entry pushes the form route. The menu is expanded to the screen width so long text stays readable. Alternative: a dialog list; rejected because the user asked for a dropdown. The text field of the dropdown is not editable (no typing to filter).
- **Form** `DetectiveFormScreen`: a read-only block with the thought, two `ClueListField` widgets (a list of text fields with an add button and a remove button per row) and a multi-line statement field. The form starts empty or from the saved record, filled once when both the thought and the record have loaded; later stream updates (for example right after saving) do not overwrite what the user is typing. Alternative: bind fields straight to the stream; rejected because it resets the cursor on every emission.
- **Save** validates with `validateDetective`, shows the statement message under the field when it fails, otherwise calls `saveRecord` and then `showModalBottomSheet` with `isDismissible: true` and `enableDrag: true`. It never closes itself. The sheet has one "Go to Thoughts" button that closes the sheet. Navigation to `/thoughts` hangs off the sheet's `whenComplete`, so the button, tapping outside, swiping down and Back all take the same path (DE-019, DE-020).
- **Leaving unsaved** needs nothing: nothing is written until Save (DE-015).
- **Accessibility:** 48dp targets for add and remove buttons, labelled fields, and a `Semantics` label on each dropdown entry that includes the done mark.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [`DropdownMenu` with tall multi-line entries can look cramped or truncate] → set the entry height and `menuHeight` explicitly and check on a small screen; if it still fails, fall back to a `showModalBottomSheet` list and tell the user, since that changes what they asked for.
- [Records and the done set update after saving while the sheet is open] → the picker is not on screen then, and the form ignores later emissions once filled.
- [Drift streams leave timers in widget tests] → follow the `ThoughtsTestApp` pattern: real in-memory database through `tester.runAsync`, fixed fake time, unmount and pump before closing.
- [User adds many blank rows] → blank clues are dropped on save, so there is no cap needed for v1.

---
status: done
depends_on: [T001]
---

# Design

## Context

`ThoughtFormBody` holds a `_happenedAt` and shows `HappenedAtField` (a date picker followed by a time picker) on capture, edit and the exercise picker's new-thought form. `ThoughtInput` carries `happenedAt`, `ThoughtField.happenedAt` exists, and `validateCapture` and `validateEdit` reject a moment in the future (`happenedAtFutureMessage`). `ThoughtsDao.createThought` and `updateThoughtText` take an optional `happenedAt`; `new_thought_screen`, `edit_thought_screen` and `exercise_pick_screen` pass it through. After T001 nothing shows or sorts by it. The column `happened_at` is still `NOT NULL`. See the mockup frames for the forms.

## Goals / Non-Goals

**Goals:**
- No form, input, validator or DAO call knows about when it happened.

**Non-Goals:**
- The column and `ThoughtSummary.happenedAt` stay until T003.

## Decisions

- **Input and validation**: remove `happenedAt` from `ThoughtInput` (and its capture and edit subclasses), remove `ThoughtField.happenedAt`, `happenedAtFutureMessage` and `_happenedAtErrors`, and drop the `happenedAt` and `now` arguments the validators only needed for it. Rationale: a rule about a field that no longer exists should not stay behind.
- **Form body**: delete `_happenedAt`, its initial value, its error handling and the `HappenedAtField` widget from `thought_form_body.dart`; the spacing between the Anxious thought field and the priority question stays `Spacing.xl`.
- **Delete** `lib/features/thoughts/widgets/happened_at_field.dart` and `test/features/thoughts/widgets/happened_at_field_test.dart`.
- **DAO**: `createThought` loses its `happenedAt` parameter and, while the column still exists, writes `happenedAt: timestamp` itself so the `NOT NULL` insert holds; T003 removes that line with the column. `updateThoughtText` loses the parameter and never touches the date, so an edit cannot move a thought (TC-048). The save time is still set once, in `createThought`.
- **Screens**: `new_thought_screen`, `edit_thought_screen` and `exercise_pick_screen` stop passing `happenedAt`; the edit screen no longer reads `thought.happenedAt` for the initial value.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [A temporary `happenedAt: timestamp` write remains in `createThought`] → It is one line, named in this design, and T003's tasks delete it.
- [Many tests build forms with a date] → The tasks update them in the same ticket.

---
status: done
depends_on: [T001]
---

# Design

## Context

After T001 a thought has a stored `happenedAt`, but nothing sets or shows it: `ThoughtFormBody` (shared by the capture screen, the edit screen and the exercise picker) has two text fields, the rating slider on capture and Save; `ThoughtText` and `NewThoughtInput` carry only text and rating; the validators check only those; `ThoughtRow` shows `formatThoughtDate(createdAt)`. Behavior is in the `thought-capture`, `thought-list` and `exercise-thought-picker` deltas.

## Goals / Non-Goals

**Goals:**
- A date and time field in the shared form body, on every screen that uses it.
- The no-future rule, with its error on the field.
- The card showing when the thought happened.

**Non-Goals:**
- No change to the rating slider, belief rating history or the save time.
- No new date format, no relative dates.

## Decisions

- **Input types.** `ThoughtText` gains `happenedAt` (epoch milliseconds), so `NewThoughtInput`, which extends it, carries it too. `ThoughtField` gains `happenedAt` and a message constant ("Choose a time that is not in the future"). Both validators take `happenedAt` and an optional `now` (milliseconds, default the current time) so the future check is testable; a value later than `now` fails on that field, and every other rule is unchanged.
- **The field.** A new `HappenedAtField` in `lib/features/thoughts/widgets/`. It is an `InkWell` over an `InputDecorator` labelled "When it happened", showing `formatThoughtDate(value)`, with a calendar icon and the error text under it. The decorator's own height is above 48dp, so the touch target is met without extra sizing. Tapping it calls `showDatePicker` (first date 1 January 2000, last date today, starting on the current value) and, if a date was chosen, `showTimePicker` (starting on the current time). Cancelling either one keeps the old value (TC-032). Alternative: a free text date field; rejected as error-prone, and the Material pickers were what was asked for.
- **Form body.** `ThoughtFormBody` keeps `happenedAt` in its state, between the thought field and the rating. Create mode starts at `DateTime.now()` read once when the body is built (so a fresh body in the picker starts at the moment it is revealed); edit mode starts at `initial.happenedAt`. The value goes into the validator and the callbacks. The body takes an optional `now` function so tests can fix the clock. Edit mode shows the field too and still has no slider.
- **Callers.** `NewThoughtScreen` and the picker's create handler pass `input.happenedAt` to `createThought`. `EditThoughtScreen` reads `happenedAt` from the thought into `ThoughtText` and passes the edited value to `updateThoughtText`.
- **Card.** `ThoughtRow` shows `formatThoughtDate(thought.happenedAt)` on the same line, with the same style and no label, and its accessibility label uses the same value. `createdAt` is no longer read by any screen.
- **Tests with time.** Widget tests fix the clock through the body's `now` and drive the pickers by tapping a day and the OK buttons; pure rules are tested on the validators directly.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [The default read at form-build time is already a few seconds old when the user saves] → that is fine for the future check, because the saved value is earlier than the later "now"; only a value the user pushes ahead of now is rejected.
- [Picking today's date and a later time of day makes an error the user did not expect] → the error names the problem on the field and keeps the form as it was.
- [The time picker's 12 and 24-hour look follows the device] → it only chooses a time; the saved value and the card use one fixed format.
- [Tests that open a date picker are fragile] → keep them to the few scenarios in the spec and reuse one helper that taps the day and OK.
- [A form body with another field makes the picker screen taller] → it already scrolls.

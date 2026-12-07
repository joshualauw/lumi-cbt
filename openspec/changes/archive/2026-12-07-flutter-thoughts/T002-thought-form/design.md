---
status: done
depends_on: [T001]
---

# Design

## Context

T001 provides the DAO, providers, input rules and date formats. The Expo version had one `ThoughtForm` component used for capture and edit, a `RatingPicker`, and two screens that save and return. See `proposal.md`, and the `thought-capture` spec for the scenarios this ticket covers (TC-001 to TC-003, TC-005 to TC-011, TC-015).

## Goals / Non-Goals

**Goals:**
- One form for capture and edit, with the edit mode hiding the rating.
- The rating slider moves in whole numbers 0 to 10 and starts at 5.
- Errors appear on the field, and nothing is saved until the input is valid.

**Non-Goals:**
- No list or detail (T003). The routes exist and can be opened by path in tests.
- No unsaved-changes warning on leaving the form; the spec says leaving simply saves nothing.

## Decisions

- **One `ThoughtForm` widget** in `lib/features/thoughts/widgets/` with two modes: create (shows the rating, returns text and rating) and edit (starts from the existing text, no rating, returns text). A sealed or two-constructor shape keeps the types honest so edit cannot submit a rating. Alternative: two separate forms; rejected as duplicated fields and error handling.
- **`RatingPicker`** is a Material `Slider` from 0 to 10 with 10 divisions, so only whole numbers are possible (TC-006), starting at 5 (TC-015). There is no number readout: the slider alone shows the rating, with the value bubble Material shows while dragging, and the end labels "0 = not at all" and "10 = completely". The slider announces itself and its value to screen readers through its semantic label "Belief rating". Alternative: a large number above the slider (the first version); dropped after trying it on the device.
- **Fields** are two multiline `TextField`s with visible labels "Situation" and "Anxious thought" and hint text as in the Expo app. Validation runs on Save using the T001 rules; the error text shows under the field and as the field's error decoration. Errors clear on a valid Save.
- **Routes** `/thoughts/new` and `/thoughts/:id/edit` are top-level routes beside the shell, opened with `push`, so they cover the bottom bar and Back returns to where the user came from. Alternative: nested routes inside the Thoughts branch, which would keep the bar visible; rejected to match the Expo behavior and give the form the full screen.
- **Saving and leaving:** a valid create saves through the DAO, then returns to the Thoughts list (`go('/thoughts')`). A valid edit saves, then pops back to the detail. Cancel and the system Back pop without saving (TC-007, TC-011); if there is nothing to pop (a deep link), go to `/thoughts`.
- **Edit of an unknown id** leaves the screen at once, as the Expo screen did.
- **Tests:** widget tests with a real in-memory database wrapped through `tester.runAsync`, so saved rows are readable afterwards. The T001 provider and DAO are exercised end to end here.
- **Accessibility:** all buttons at least 48dp, inputs labelled, errors announced.

## Risks / Trade-offs

- [A real Drift database inside widget tests can hang under the test clock] → run database calls inside `tester.runAsync`; if that proves flaky, fall back to overriding the providers with a small in-memory fake and keep the DAO covered by its own T001 tests. Decide at apply time, not later.
- [Keyboard covers the Save button on small screens] → the form scrolls, and Save sits at the end of the scroll view.
- [Forms that pop after saving can race the stream update] → return only after the DAO call completes.
- [Without a number, the chosen value is only readable from the slider position and the bubble while dragging] → the detail shows "N / 10" after saving, and the slider's semantic value announces it.

## Outcome (recorded at apply time)

- The real in-memory database works in widget tests, so the fake-provider fallback was not needed. The shared helper `test/helpers/thoughts_test_app.dart` pumps the real routes over it.
- Three rules keep it from hanging: database calls go through `tester.runAsync`; the helper's `settle` pumps fixed amounts of fake time and never `pumpAndSettle` (a loading spinner animates forever); and teardown unmounts the app and pumps fake time before closing the database, because Drift closes streams with a timer on the test clock.
- `build_runner` regenerates `*.g.dart` files on every table or DAO change; the committed copies must be regenerated before running tests.

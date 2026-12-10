---
status: done
depends_on: [T001]
---

# Design

## Context

`RatingPicker` (`lib/features/thoughts/widgets/rating_picker.dart`) is the 0 to 10 slider used for the belief rating: it starts unset, shows a value bubble, and has fixed labels "0 = not at all" and "10 = completely", the semantic label "Belief rating" and the hint "Move the slider to choose a rating". The rescore dialog is the model for a dialog with a quote of the thought, a picker, Cancel and a filled Save. `thoughtsProvider` streams every thought, newest first. See proposal.md, the spec `exposures`, and the mockup frames "Which thought did you face?", "How did it go? (unset)", "How did it go? (chosen)" and "Edit exposure".

## Goals / Non-Goals

**Goals:**
- The thought picker sheet and the How did it go? dialog, usable for adding and editing, with no screen wiring yet.

**Non-Goals:**
- The Diary card and its buttons (T003).

## Decisions

- **Reuse the slider, not a copy**: `RatingPicker` gets optional parameters `lowLabel`, `highLabel`, `semanticLabel` and `unsetHint`, defaulting to the belief rating wording, so every existing call is unchanged and its tests keep passing. The exposure dialog passes "0 = badly", "10 = great", "Score" and "Move the slider to choose a score" (EX-015, EX-016, EX-043). The `previousValue` marker is not used here.
- **Unset is not zero**: the dialog holds `int? score`, null until the slider is moved, so 0 is a real choice (EX-023). Save is disabled while it is null (EX-016).
- **Dialog**: `showExposureDialog(context, {thoughtId, situation, anxiousThought, day, existing})` returns true when saved. It shows the title "How did it go?" (the same title for adding and editing), the anxious thought as a quote in `bodyLarge`, the slider, and a multi-line `TextField` labelled "Note (optional)", then Cancel and a filled Save, mirroring the rescore dialog. It never reads or shows the belief rating (EX-039). The note is trimmed on save (EX-021).
- **Sheet**: `showThoughtPickerSheet(context, {day})` is a modal bottom sheet titled "Which thought did you face?" listing `thoughtsProvider`, each row the situation (`bodyMedium`, muted) over the anxious thought (`bodyLarge`) in a tappable row at least 56 high. A thought that has an exposure on `day` shows a trailing tag "Logged 7/10"; tapping it returns that exposure so the caller edits it (EX-011). With no thoughts it shows "You have no thoughts yet. Capture one in Thoughts first." (EX-012). The sheet scrolls and is capped at 70% of the screen height.
- **Result type**: the sheet returns a small sealed result, either the chosen thought (new) or the existing exposure (edit), so the caller needs no second lookup.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Adding labels to a shared slider could change the belief rating screens] → Defaults reproduce today's text exactly, and the existing rescore, capture and picker tests are the guard.
- [A long list of thoughts in a sheet] → It scrolls; searching the list is out of scope for one person's thoughts.

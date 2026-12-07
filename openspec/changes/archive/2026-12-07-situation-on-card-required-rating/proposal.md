# Proposal

## Why

Two things from using the app. On the list, the thought card without its situation loses the context that makes a thought recognizable at a glance, so the situation comes back, quietly. On capture, the rating slider starts at 5, so a user who never touches it records a "5" they did not choose; the belief rating is the number everything else (rescoring, comparing attempts) is measured against, so it should be a deliberate answer.

## What Changes

- **Thought card (list row):**
  - The situation returns, **above** the anxious thought, in the muted color and one line (cut with an ellipsis), as the first version of the row had it.
  - The anxious thought is a little larger than the situation (the situation one step smaller), still two lines at most.
  - The rating line stays tight under the thought, then a small gap, then the date and time (unchanged).
- **Capture form (new thought only):**
  - The belief rating starts **unset** (no value chosen). The slider is shown in a muted, not-chosen look until the user touches it.
  - The rating is **required**: saving without choosing one shows an error on the rating and saves nothing.
  - Once chosen, the slider behaves as before (whole numbers 0 to 10). The edit form is unchanged (no rating there).
- Spec follow-through: `thought-list` row requirement says the situation is shown (reversing the previous change's "A row SHALL NOT show the situation"); `thought-capture` capture requirement says the rating starts unset and is required.

Assumptions (minor, recorded rather than asked): "muted" is the theme's `onSurfaceVariant`, the same muted color the date uses; the situation is one line, as in the original card; the unset slider sits at the middle in a greyed look and a short hint says to move it; the rating error text is "Choose a rating"; no stored data changes.

**Out of scope:** the capture form's other fields, the edit form, the detail screen, Rescore, any change to what is stored, the Exercises area.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-list`: a row shows the situation again, above the anxious thought and quieter than it. Scenario TL-011 ("Situation stays off the row") is retired, and TL-012 is added for the new behavior; TL-001 is reworded.
- `thought-capture`: the belief rating starts with no value chosen and must be chosen before saving. Scenario TC-015 ("Default rating") is retired; TC-016 (error when not chosen) and TC-017 (starts unset) are added.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | required-rating | — | Rating starts unset: validator, picker unset look, form error, updated capture tests (TC-001, TC-006, TC-016, TC-017) |
| T002 | card-situation | — | The situation above the thought in the muted color and one size smaller, updated list tests (TL-001, TL-012) |

## Impact

- **Code:** `lib/features/thoughts/logic/thought_input.dart`, `lib/features/thoughts/widgets/rating_picker.dart`, `lib/features/thoughts/widgets/thought_form.dart`, `lib/features/thoughts/widgets/thought_row.dart`, and the tests for the validator, the picker, the form, the capture screen and the list.
- **Dependencies:** none added.
- **Specs:** `thought-list` and `thought-capture` each get a delta (one MODIFIED requirement each; two retired codes, three new codes).
- **Docs:** `GLOSSARY.md` does not change (Belief rating, Situation and Anxious thought are used as defined; "Set at capture" still holds). `ARCHITECTURE.md` does not change.
- **Git:** all work stays on `experiment/flutter`; nothing is committed unless the user asks.

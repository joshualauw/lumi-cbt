---
status: done
depends_on: []
---

# Design

## Context

Today `RatingPicker` takes a non-null `int value`, the capture form starts at `RatingPicker.initial` (5), and `validateNewThought` takes a `num` rating that is always set. The `thought-capture` delta in this change makes the rating start with nothing chosen and required (TC-016, TC-017), and retires TC-015 ("Default rating"). The edit form has no rating and is untouched. See `proposal.md`.

## Goals / Non-Goals

**Goals:**
- A new thought cannot be saved until the user has actively chosen a rating.
- The unset slider is visibly "not chosen", so nobody mistakes the middle position for an answer.
- Once chosen, everything behaves as before: whole numbers 0 to 10, value bubble while dragging, first belief rating stored.

**Non-Goals:**
- No change to the edit form, the detail, or what is stored.
- No change to the 0 to 10 range or the end labels.

## Decisions

- **State:** the create form holds `int? _rating`, starting `null`. `RatingPicker.value` becomes `int?`, and `RatingPicker.initial` is removed. Alternative: a separate "touched" boolean next to a default of 5; rejected, a nullable value says exactly what the spec says and cannot disagree with itself.
- **Validator:** `validateNewThought` takes `int? rating`. `null` fails on the rating field with `ratingRequiredMessage` ("Choose a rating"). A value outside 0 to 10 keeps `ratingInvalidMessage` as a safety net, though the slider cannot produce one. Taking an `int?` also drops the "not a whole number" case, which the type now rules out.
- **Unset look:** with no value, the slider sits at the middle in a muted look (greyed thumb and track from the theme's `onSurface` at low opacity, no value bubble), and a short muted hint under it says "Move the slider to choose a rating". Once chosen it uses the normal slider look and shows the bubble while dragging. Alternative: eleven choice chips (0 to 10), which have a natural "none selected" state; rejected, the spec and the user's flow are built around a slider.
- **Choosing:** the first `onChanged` sets the value. A tap on the thumb without moving may not call `onChanged`, so `onChangeEnd` also sets the value (the unset slider's position, 5) when nothing is chosen yet.
- **Accessibility:** the slider keeps the "Belief rating" label, and while unset its semantic value reads "Not chosen yet" (through `semanticFormatterCallback`), then the number once chosen.
- **Error:** shown in the error color under the picker (the form already prints per-field errors there), and cleared as soon as a rating is chosen or the next Save is valid.
- **Tests:** the validator, picker, form and capture-screen tests change; the default-5 test (TC-015) goes away. Other capture tests choose a rating before saving.
- **Specs:** the `thought-capture` delta in this change is applied at archive.

## Risks / Trade-offs

- [A tap on the unset thumb may not select 5] → `onChangeEnd` also selects; a widget test taps the thumb without moving, and if Flutter still does not report it, wrap the slider in a small tap handler for the unset state.
- [The greyed middle position still reads as "5"] → greyed look plus the hint text; judged on the device, and the hint wording is one string.
- [Tests that used to save without touching the slider now fail validation] → each such test chooses a rating first (a drag to an end, as the existing rating tests do).
- [Retired code TC-015 being reused later] → the code stays retired; the new scenarios use TC-016 and TC-017.

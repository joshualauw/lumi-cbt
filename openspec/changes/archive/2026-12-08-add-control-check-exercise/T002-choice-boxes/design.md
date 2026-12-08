---
status: done
depends_on: []
---

# Design

## Context

See proposal.md. `PriorityPicker` (`lib/features/thoughts/widgets/priority_picker.dart`) draws three equal boxes with a green border and highlighted text on the chosen one. Control check needs the same look with other labels, so the boxes must be one shared widget. ARCHITECTURE.md Structure puts widgets used by two or more features in `lib/shared/`.

## Goals / Non-Goals

**Goals:**
- One generic three-box choice widget, used by Priority and Control check.
- No visible or behavioral change to Priority.

**Non-Goals:**
- Any new look; more than three options.

## Decisions

- **Widget**: `ChoiceBoxes<T>` in `lib/shared/choice_boxes.dart`, taking `options` (a list of `ChoiceOption<T>` with a value and a label), the chosen `value` (nullable, none chosen at first) and `onChanged`. Each box is at least 48dp tall, shares the semantics of the current boxes (button, selected state, label) and uses the theme's primary color for the chosen box.
- **PriorityPicker stays**: it keeps its name and public API (`value`, `onChanged`, `label`) and builds `ChoiceBoxes<ThoughtPriority>`. Existing callers and its tests do not change. Alternative: delete it and call `ChoiceBoxes` directly from the form; rejected, it would spread the Low/Medium/High labels over the thoughts feature.
- **Test location**: the box-level tests move to `test/shared/`; `PriorityPicker`'s tests keep covering the labels and the priority mapping.

## Risks / Trade-offs

- [The refactor changes how Priority looks] → the existing picker tests (TC-033, TC-035, TC-036, TC-037) must pass unchanged.

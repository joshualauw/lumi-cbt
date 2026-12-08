---
status: done
depends_on: []
---

# Design

## Context

See proposal.md. Body feelings needs one group of multi-select pills: the places, shown wrapped. Single choices already have `ChoiceBoxes` in `lib/shared/`; there is no multi-select pill widget yet. A first version also had a sideways-scrolling and a dense mode for per-place feeling pills; those pills were dropped from the exercise, so those modes are dead code and are removed.

## Goals / Non-Goals

**Goals:**
- One `PillChips<T>` widget: a wrapped multi-select group with the same selected look as the other pickers and 48dp tap targets.

**Non-Goals:**
- Single-choice behavior (that is `ChoiceBoxes`), scrolling or dense pills, any Body feelings logic.

## Decisions

- **Location**: `lib/features/exercises/widgets/pill_chips.dart`. Only the exercises feature uses it today. If another feature needs it, it moves to `lib/shared/` then, as ARCHITECTURE.md Structure says.
- **API**: `options` as a list of the existing `ChoiceOption<T>` (value and label), `selected` as a `List<T>` and `onToggle(T)`. The widget keeps no selection of its own. The selection stays a list, not a set, so the widget needs no change if a later use cares about the order of taps.
- **Look**: a `FilterChip` with a stadium shape, tight label padding and no check icon. It keeps the standard visual density: compact density shrinks the padded tap area to 40dp, below the 48dp rule. The selected pill has a primary-color border and bold primary text; the others have the neutral outline. Colors come from the theme's `ColorScheme`.
- **Tap target**: the chip keeps `MaterialTapTargetSize.padded`, so the pill looks small while its tap area stays 48dp tall, as ARCHITECTURE.md Accessibility asks.
- **Wrapped only**: the pills sit in a `Wrap`. The scrolling and dense modes, the 48dp tap box around a dense pill and the constants for them are removed, since nothing uses them. Alternative: keep them for a future feelings row; rejected, unused code the user did not ask for.
- **Order**: the options are shown in the order given and never reordered by selection.
- **Semantics**: each chip is a labeled control with a selected state, from `FilterChip` itself.

## Risks / Trade-offs

- [The compact look drops below 48dp] → a test checks the tap area height.
- [Removing the modes breaks a caller] → only the places row calls `PillChips`, and the analyzer and the form tests catch a leftover use.

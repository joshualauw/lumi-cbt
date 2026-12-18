---
status: done
depends_on:
  - T001
---

# Design

## Context

`SummaryScreen` hosts a hardcoded Mood chip, the shared Month chooser and a Mood-only body (`_SummaryBody`), with `MoodTrendCard` and `MetricBreakdownCard` in `summary/widgets/`. T001 supplies the type, thought and month state and `thoughtMonthSummaryProvider`. Specs: `specs/thought-summary/spec.md`, `specs/summary/spec.md`, `specs/intro-sheet/spec.md`. Look and layout: `mockup.html`.

## Goals / Non-Goals

**Goals:**
- Type chips (Mood, Thoughts) that switch the body; Month chooser stays above both.
- Thoughts body: thought chooser, heatmap card with Belief and Exposure chips, Belief rating card, Exposure card, empty states, Go to latest activity button.
- Five exposure bucket color tokens and quiet cell numbers.
- About Summary copy for Thoughts.

**Non-Goals:**
- Opening the screen from the thought detail (T003).
- Any change to the Mood body's behavior.

## Decisions

1. **Screen split**: `SummaryScreen` keeps the app bar, type chips and Month chooser and renders either the existing Mood body or a new `ThoughtsSummaryBody` (in `summary/widgets/`, since screens only host). Alternative: tabs with a `TabBarView`; rejected, the Month chooser is shared and the spec describes chips, not swipe tabs.
2. **Heatmap grid** is a plain `Column` of week `Row`s built from `monthWeeks(year, month)` (Monday first, already used by Diary). A cell is a rounded `Container` with no `InkWell`, so it cannot react to taps. Weekday header uses single letters (M T W T F S S) with the full weekday read aloud. No day-of-month numbers in cells, so the only number in a cell is the value; empty days are neutral `surfaceContainerHighest`, blank places are empty space. Cell height follows width (square, capped around 44dp). Alternative: day numbers in a corner; rejected, it competes with the value and the color.
3. **Colors**: Thoughts summary uses its own calm, lighter muted tokens in `lib/theme/summary_colors.dart` for both Belief (`summaryBeliefLowColor`, `summaryBeliefMediumColor`, `summaryBeliefHighColor`) and Exposure (`summaryExposureVeryRoughColor` to `summaryExposureGreatColor`), each at least 3:1 against both surfaces and tested in `fixed_colors_contrast_test.dart`. Heatmap cells use a soft tint of the bucket color (`Color.alphaBlend(color.withValues(alpha: 0.28), colors.surfaceContainerLow)`) so cells stay airy and cohesive with the card surface rather than heavy solid blocks, while breakdown bars and chip dots use the solid 3:1 tokens. Alternative: solid full-opacity fills; rejected, they looked too dark and out of place against Lumi's matte surfaces.
4. **Quiet numbers**: value text is `labelSmall`, regular weight, in `colors.onSurface` (or `summaryCellTextColorFor(cellFill)`), keeping >= 4.5:1 contrast against every tinted cell in both Light and Dark themes (TS-029).
5. **`MetricBarRowData` gains an optional `color`** that overrides the card's bar color, so each bar matches its heatmap bucket color (TS-033, TS-036). The card's `color` still paints the title dot. Belief rows run Unapproachable, Manageable, Comfortable with range hints; Exposure rows run Great to Very rough with range hints, matching the Sleep card's `subtitle` pattern.
6. **Shared pieces**: extract `_MetricChip` from `mood_trend_card.dart` into `widgets/metric_chip.dart` for both cards, and extract the Mood empty-state layout into `widgets/summary_empty_state.dart` (icon, title, text, optional button) for the Mood, no-thoughts and empty-month states.
7. **Thought chooser**: a Material `DropdownButtonFormField<int>` (`OutlineInputBorder`, `labelText: 'Thought'`, `isExpanded: true`, `itemHeight: null`) matching `ExposureFormScreen`'s `_ThoughtDropdown`: `selectedItemBuilder` shows `anxiousThought` on one line, and each `DropdownMenuItem<int>` shows `situation` + `anxiousThought` (minHeight 48, no Priority flag or label, TS-008). Alternative: custom tonal button + bottom sheet; rejected, inconsistent with the existing thought picker.
8. **Empty states**: no thoughts shows `summary_empty_state` with no chooser. An empty month for the thought keeps the chooser and shows the state naming the month plus a tonal button `Go to <Month Year>` calling `goTo(latestActivity)`. A missing Belief or Exposure only is handled inside the heatmap (a calm line under the chip) and the card (`Avg —`, zero rows), like the Mood cards (SU-033, SU-049).
9. **Accessibility**: each colored cell is `Semantics(label: '5 December, 7 out of 10, Manageable', excludeSemantics: true)`; the grid is a labelled container. The chosen chip uses `selected` semantics, as the Mood chips do.
10. **Intro sheet**: add the line "Thoughts — pick a thought to see a month calendar of its belief ratings and exposure scores, with counts and averages." and keep the Mood line.

No cross-cutting deviations for `ARCHITECTURE.md`.

## Risks / Trade-offs

- [A single muted tone may fail 4.5:1 for the number] → luminance-picked text color plus an all-fills test; adjust the tone if needed.
- [Seven narrow columns at large text size] → cells are numbers only and use `FittedBox` to scale down; the grid never scrolls sideways.
- [Belief colors mean high = worse, Exposure colors mean high = better, so the same green can sit on opposite numbers] → each card and chip names what it shows, and the screen reader says the bucket name; the specs fix the colors, so this is accepted.
- [Extracting the chip and empty state touches the Mood body] → covered by the existing Mood widget tests, which must stay green unchanged.

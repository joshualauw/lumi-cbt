---
status: done
depends_on:
  - T001
---

# Design

## Context

Updates `SummaryScreen` and `MoodTrendCard` to use T001's `MoodMonthSummary`, removing the inner week chooser and day-tap inspection while plotting 28–31 days of a single selected metric on its native scale with `W1`–`W4` bottom labels.

## Goals / Non-Goals

**Goals:**
- Update `SummaryScreen` to read `monthMoodSummaryProvider(month)`, remove all week-navigation wiring, and update `About Summary` intro sheet wording to describe the monthly summary.
- Rebuild `MoodTrendCard` as `Monthly trend`:
  - Single-select metric chip row (`Mood` selected by default; tapping another chip switches to `Sleep`, `Movement`, or `Eating`; tapping the active chip keeps it selected).
  - Native Y-axis: `5, 4, 3, 2, 1, 0` when `Mood` is selected (`min = 0, max = 5`); `3, 2, 1` when `Sleep`, `Movement`, or `Eating` is selected (`min = 1, max = 3`).
  - X-axis plots `28–31` daily points (`xFor(dayIndex)`) with `W1`, `W2`, `W3`, `W4` labels positioned across the four week bands (`1–7`, `8–14`, `15–21`, `22–end`) and subtle vertical band dividers at days 7, 14, 21.
  - Gaps on unlogged days (`null` entries), standalone dots for isolated logged days (`radius = 3.0`, `strokeWidth = 2.0`), and a calm `No <metric> logs this month` message if the selected metric has zero entries in a non-empty month.
  - **No tap behavior** on the chart (no `InkWell`, no `SelectedDayPanel`).

**Non-Goals:**
- Multi-series overlay or normalization.
- Touch/tap tooltips or day inspection.

## Decisions

1. **`W1`–`W4` band layout**:
   - Plot area spans `0 .. daysInMonth - 1` evenly across `size.width` (with small horizontal padding `8dp` so first/last dots never clip).
   - `W1`, `W2`, `W3`, `W4` labels sit in a 4-column `Row` directly below the plot, matching days `1–7`, `8–14`, `15–21`, `22–end` with subtle vertical `outlineVariant` dividers at `7 / daysInMonth`, `14 / daysInMonth`, and `21 / daysInMonth`.

2. **Native Y-axis mapping**:
   - `yFor(score) = padTop + (1.0 - (score - minScore) / (maxScore - minScore)) * chartHeight`.
   - For `Mood`: `minScore = 0`, `maxScore = 5`, ticks `['5', '4', '3', '2', '1', '0']`.
   - For `Sleep`, `Movement`, `Eating`: `minScore = 1`, `maxScore = 3`, ticks `['3', '2', '1']`.
   - Compact scale hint in header (`0–5` or `1–3`) so the axis meaning is self-evident.

---
status: done
depends_on:
  - T001
---

# Design

## Context

Builds the **Summary** screen UI and interactive **Mood & Daily Basics** visualization on top of T001's routes, colors, month/week period math, pure-Dart aggregation, and Riverpod providers (see `proposal.md`, `specs/summary/spec.md`, `specs/intro-sheet/spec.md`, and `mockup.html`).

## Goals / Non-Goals

**Goals:**
- Implement `SummaryScreen` with an AppBar (`Summary` + `About Summary` info action), summary-type selector chip (`Mood` selected, `showCheckmark: false`), and top **Month** chevron chooser (`< December 2026 >`, 48dp buttons, `Next` disabled on current month).
- Implement `MoodTrendCard` containing the inner **Week** chevron chooser (`< 8 – 14 Dec 2026 >`, bounded to the selected month's Monday–Sunday weeks), 4 toggleable series filter chips (`Mood`, `Sleep`, `Movement`, `Eating`), a custom `CustomPainter` 7-day `0–5` trend chart with Option A gaps, full-column 48dp+ tap targets for `Mon`–`Sun`, vertical selection highlight, inline day-detail readout panel, and an empty-week state when a week has no data inside a non-empty month.
- Implement month-scoped horizontal bar breakdown cards (`MetricBreakdownCard`) for Mood (6 rows, `0–5` avg), Sleep (3 rows, `1–3` avg), Movement (3 rows, `1–3` avg), and Eating (3 rows, `1–3` avg).
- Implement a calm empty-month state when no data exists in the selected month.
- Register the `About Summary` intro sheet using the shared `showIntroSheet` / `InfoIconButton` widgets.

**Non-Goals:**
- Adding a third-party charting library.
- Editing Diary entries or Daily basics directly from the Summary screen.
- Yearly timeframe selector or additional summary types beyond `Mood`.

## Decisions

1. **Two-level period hierarchy**:
   - Top bar (`< December 2026 >`) lives directly below the `Mood` type chip and governs the entire screen's month scope (empty-month check + all four monthly breakdown cards).
   - Inner week bar (`< 8 – 14 Dec 2026 >`) sits at the top of `MoodTrendCard` so it is visually clear that the week selector scopes *only* the 7-day line chart while the breakdown cards below reflect the full month.

2. **Custom `CustomPainter` `0–5` trend chart (`MoodTrendChart`)**:
   - Uses a `CustomPainter` inside a `LayoutBuilder` + `Stack` overlay of 7 equal-width `Expanded` `InkWell`/`Semantics` columns (`Mon`–`Sun`, each >= 48dp tall) for reliable tap targets and screen-reader labels.
   - **Y-axis (`0` to `5`)**:
     - Left axis shows numeric labels `5, 4, 3, 2, 1, 0` aligned with subtle horizontal gridlines (`colorScheme.outlineVariant`).
     - `yFor(score) = padTop + (1.0 - (score / 5.0)) * chartHeight`.
     - Mood plots on exact integers `0..5`; Sleep, Movement, and Eating plot on `0.0`, `2.5` (halfway between `2` and `3`), and `5.0`.
   - **Lines & dots**:
     - Option A gaps: segments drawn (`strokeWidth = 2.5`, `StrokeCap.round`) only between consecutive days `i` and `i + 1` where both values are non-null.
     - Dots drawn with a `surfaceContainerLow` halo ring so overlapping points remain readable; selected day enlarges dots slightly and draws a soft vertical highlight band.
     - When all 4 filter chips are toggled off, renders centered prompt `Select at least one metric to plot`.
     - When the selected week has no data (inside a non-empty month), renders a calm centered message `No entries this week` inside the chart area while keeping the week chevron controls active.

3. **Day-detail readout panel (`SelectedDayPanel`)**:
   - Appears directly inside `MoodTrendCard` beneath the `M T W T F S S` labels whenever a day index (`0..6`) is selected.
   - Displays the formatted day header (e.g. `Tuesday, 9 December 2026`) and a 2x2 grid of real values (Mood emoji + name, Sleep hours + bucket, Movement label, Eating label, or `—` when unlogged; or `No data logged for this day.` when all 4 are unlogged).
   - Switching either month or week resets `_selectedDayIndex = null`.

4. **Month-scoped horizontal bar breakdown cards (`MetricBreakdownCard`)**:
   - Preceded by a subtle section label `Monthly averages & counts` (or clearly scoped under the month header).
   - Each card (`surfaceContainerLow`, 16dp radius) shows:
     - Colored dot + title on the left, pill badge (`Avg 3.40 / 5` for Mood, `Avg 2.40 / 3` for Sleep/Movement/Eating, or `Avg —` when unlogged) on the right.
     - Horizontal bar rows ordered high-to-low, where each bar fills `count / loggedDaysForMetric` (0 when unlogged) so proportions stay readable whether the user logged 5 days or 30 days in the month, with the exact integer count right-aligned at the end.

5. **Empty-month state**:
   - Rendered below the top Month chooser (keeping the `Mood` chip and `< Month >` controls active) with `Icons.insights_outlined`, `No entries this month`, and `Log a mood or daily basics in Diary to see your monthly summary.`

## Risks / Trade-offs

- **Two stacked chevron bars feeling busy** -> Giving the top Month chooser a clean standalone header row and nesting the Week chooser compactly inside `MoodTrendCard`'s header establishes clear visual hierarchy (Month = whole screen, Week = trend card only).
- **Theme guard test compliance** -> All colors come strictly from `Theme.of(context).colorScheme` and `lib/theme/summary_colors.dart`; no `Color(...)` or `Colors.*` literals in `lib/features/summary/`.

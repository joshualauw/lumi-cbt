# Proposal

## Why

Plotting all four metrics together on a normalized `0–5` weekly chart with an inner week chooser felt cluttered and made the scores harder to read at a glance. Switching the Mood trend chart to a **single-metric, full-month (`W1`–`W4`)** view on each metric's **native scale** removes normalization formulas, eliminates the extra week chevron, and keeps the entire Summary screen cleanly scoped to the selected month.

## What Changes

- **Remove** the inner Monday–Sunday week chooser (`selectedSummaryWeekProvider`, `SummaryWeek`, `weekMoodTrendProvider`) and **remove** day-tap selection / `SelectedDayPanel` from the Mood trend card.
- **Replace** `Weekly trend` with **`Monthly trend`** (scoped to the top `< Month >` chooser):
  - Plots all `28–31` days of the selected month left-to-right, labeled by four week bands (`W1`, `W2`, `W3`, `W4` for days `1–7`, `8–14`, `15–21`, `22–end`), leaving gaps on unlogged days.
  - Uses a **single-select** metric chip picker (`Mood` selected by default; tapping another chip switches to `Sleep`, `Movement`, or `Eating`).
  - Retains each metric's **native score** on the Y-axis with no normalization formula: `Mood` on `0–5` (`5, 4, 3, 2, 1, 0`), and `Sleep` (still bucketed `1–3`), `Movement` (`1–3`), and `Eating` (`1–3`) on `1–3` (`3, 2, 1`).
- Update the `About Summary` intro sheet copy to reflect the monthly trend and monthly averages/counts.

## Capabilities

### Modified Capabilities

- `summary`: Replace weekly normalized multi-series trend and day-tap readout with a month-scoped single-series `Monthly trend` (`W1`–`W4`) using each metric's native scale (`0–5` Mood; `1–3` Sleep, Movement, Eating).
- `intro-sheet`: Update `About Summary` sheet wording to describe the monthly trend and monthly counts/averages.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | monthly-trend-data | — | Replace weekly period/trend models and providers with `MoodMonthTrend` using native metric scores across the selected month. |
| T002 | monthly-trend-ui | T001 | Update `SummaryScreen` (`About Summary` copy, single `< Month >` scope) and rebuild `MoodTrendCard` as `Monthly trend` (`W1`–`W4`, single-select chips, native Y-axis, no tap behavior). |

## Impact

- **GLOSSARY.md**: Proposed post-archive wording tweak on `Summary` feature row ("weekly 0–5 alignment trend" -> "monthly trend").
- **Out of scope**: Tap-to-inspect day details, multi-series overlay, custom date ranges, yearly view, and database schema changes.
- **Affected code**: `lib/features/summary/logic/summary_period.dart`, `lib/features/summary/logic/mood_summary.dart`, `lib/features/summary/providers/summary_providers.dart`, `lib/features/summary/widgets/mood_trend_card.dart`, `lib/features/summary/screens/summary_screen.dart`, and mirrored tests under `test/features/summary/`.
- **UI**: yes

# Proposal

## Why

Lumi captures daily Mood and Daily basics in the Diary, but offers no visual way to review monthly patterns or week-by-week alignment to share with a therapist. Adding a dedicated **Summary** area—starting with a **Mood** summary that combines Mood and Daily basics—gives the user an in-app, calm, chart-based view without needing a premature PDF export.

## What Changes

- Add a fifth top-level area, **Summary**, to the bottom navigation bar between **Supplements** and **Settings** (`Diary`, `Thoughts`, `Supplements`, `Summary`, `Settings`), routed at `/summary`.
- Add an `About Summary` info icon and intro sheet on the Summary screen, following the existing top-level area intro sheet pattern.
- Introduce the Summary screen container with a summary-type selector (starting with **Mood**, designed to host additional summary types later) and two-level period navigation:
  - A top **Month** chevron chooser (`Prev` / `Next` month, capped at the current month) that scopes the **Monthly averages & counts** breakdown cards to the selected month.
  - An inner **Week** chevron chooser inside the trend card that steps through the Monday–Sunday weeks overlapping the selected month (4–5 weeks, defaulting to the current week on the current month and the first week on past months, capped at the current week) and scopes only the 7-day trend chart.
- Add the **Mood** summary view combining Mood and Daily basics:
  - A `0–5` normalized 7-day trend chart (Y-axis `0` to `5`) plotting Mood, Sleep, Movement, and Eating in distinct theme-governed colors—Mood on its exact `0–5` steps (`Awful` = 0 .. `Great` = 5) and Sleep, Movement, and Eating mapped from `1–3` onto `0.0`, `2.5`, and `5.0`—leaving gaps on unlogged days, with toggleable series chips and tappable day columns that reveal the day's exact logged values.
  - Month-scoped horizontal bar cards showing category counts and floating-point averages (2 decimal places): Mood on `0–5` (`Awful` = 0 .. `Great` = 5, matching the chart Y-axis), Sleep bucketed to `1–3` (`Good` = `7.0–9.0 h`, `Okay` = `6.0–6.5 h` or `9.5–10.0 h`, `Poor` = `< 6.0 h` or `> 10.0 h`), Movement on `1–3` (`None`, `Light`, `Active`), and Eating on `1–3` (`Bad`, `Okay`, `Good`).
- Add date-range stream queries (`watchRange`) on `DiaryEntriesDao` and `DailyBasicsDao` (no schema migration required).

## Capabilities

### New Capabilities

- `summary`: Top-level Summary area with summary-type switching, month and within-month weekly navigation, interactive `0–5` normalized Mood & Daily basics trend chart, day readout, and month-scoped per-metric counts and averages.

### Modified Capabilities

- `app-navigation`: Add Summary as the fifth bottom-bar area between Supplements and Settings.
- `intro-sheet`: Add the About Summary info icon and intro sheet to the Summary screen.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | summary-navigation-and-data | — | Add Summary route/tab, DAO range queries, theme series colors, month/week & aggregation logic, and Riverpod providers. |
| T002 | summary-mood-screen-and-charts | T001 | Build the Summary screen, month & week choosers, `0–5` Mood & Daily basics interactive trend chart, day detail readout, monthly horizontal bar count/average cards, and About Summary sheet. |

## Impact

- **GLOSSARY.md users/features**: Serves both **Me** (reviewing monthly stats and weekly alignment) and **Therapist** (viewing concise visual progress during sessions). Introduces the **Summary** top-level feature.
- **Proposed glossary updates (post-archive)**:
  - Add **Summary** to Features (a top-level area hosting visual summaries of Lumi data, starting with monthly Mood & Daily basics averages/counts and a weekly trend chart).
  - Clarify **Mood** term: Mood is still shown as emoji and name on Diary entries, while Summary may display a monthly numeric average (on a `0–5` scale) and `0–5` trend position.
- **Out of scope**: Yearly timeframe (deferred past v1), custom date ranges, additional summary types (e.g. Thoughts/Beliefs, Exposures), PDF/image export, and database schema changes.
- **Affected code/data**: `lib/app/app_shell.dart`, `lib/app/router.dart`, `lib/db/daos/diary_entries_dao.dart`, `lib/db/daos/daily_basics_dao.dart`, `lib/theme/summary_colors.dart`, new feature folder `lib/features/summary/`, and mirrored tests under `test/`. No Drift schema migration; no backup format change.
- **UI**: yes

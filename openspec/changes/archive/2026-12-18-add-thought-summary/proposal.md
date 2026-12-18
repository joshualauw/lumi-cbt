# Proposal

## Why

Summary only reviews Mood and Daily basics, so nothing shows how the user's belief in a single thought, or how facing it, moved over recent weeks. Belief ratings and Exposure scores are already saved with dates; the only way to see them is the Belief rating history sheet on the thought detail, which lists every rating of all time and says nothing about Exposures. A Thoughts summary, scoped to one thought and one month, answers "is this thought loosening?" and replaces that sheet.

## What Changes

- Summary gets a second summary type, **Thoughts**, beside **Mood** in the type selector. The shared month chooser stays and scopes the Thoughts summary too.
- Thoughts summary adds a **thought chooser** below the month chooser. Thoughts are listed highest Priority first, newest first inside a Priority; the first one is selected by default.
- A **heatmap** card shows one calendar month (Monday first) for the chosen thought, with two chips: **Belief** and **Exposure**. A day with a value is a colored cell holding a small number; other days stay neutral. A cell has no tap behavior.
  - Belief: each day shows the day's last Belief rating, colored by the existing three bands (Comfortable, Manageable, Unapproachable).
  - Exposure: each day shows that day's Exposure score, colored by five new buckets (0–2, 3–4, 5–6, 7–8, 9–10).
  - The number is small and quiet so the color carries the picture.
- Two **breakdown cards** for the chosen thought and month: Belief rating (average out of 10, bars for the three bands) and Exposure (average out of 10, bars for the five buckets).
- No Priority trend, Priority card or Shift chip.
- A month with nothing for the chosen thought shows a calm empty state with a button to the month of its latest activity. No Thoughts at all shows an empty state pointing to Thoughts.
- **BREAKING**: remove the thought detail's **Belief rating history sheet** (the timeline). The View history button now opens Summary on Thoughts, with that thought selected and the current month. Older months are reached with the month chooser.
- Update the About Summary intro sheet copy to mention Thoughts.

## Capabilities

### New Capabilities

- `thought-summary`: Summary's Thoughts type: thought chooser ordered by Priority, Belief and Exposure heatmap for one month, bucketed breakdown cards with averages, empty states, and opening from a thought's detail.

### Modified Capabilities

- `summary`: the type selector now holds Mood and Thoughts and switches the body; the Month chooser scopes both types.
- `thought-detail`: View history opens Summary on Thoughts instead of a timeline sheet; the sheet and its requirements are removed.
- `intro-sheet`: the Summary sheet describes Mood and Thoughts.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | thought-summary-data | — | Summary type and selected-thought state, Priority-ordered thought list, monthly Belief and Exposure series, bucketing, counts and averages, live providers. |
| T002 | thought-summary-ui | T001 | Type chips, thought chooser, Belief and Exposure heatmap card, two breakdown cards, empty states, bucket color tokens, About Summary copy. |
| T003 | history-opens-summary | T002 | View history on the thought detail opens Summary on that thought and the current month; remove the history sheet. |

## Impact

- **GLOSSARY.md** (proposed, applied after archive): the Summary feature row and Summary term gain Thoughts: per-thought monthly heatmaps and bucketed counts and averages of Belief ratings and Exposure scores. The Rescore term's "Earlier ratings stay as history, shown on the thought" changes to say they are shown in Summary. No new term.
- **Out of scope**: Priority trend or card, Shift (change) chip, all-time or multi-month ranges, tapping a cell, a thought's rating timeline, comparing thoughts, therapist-facing export, schema or Backup changes.
- **Affected code**: `lib/features/summary/` (logic, providers, screen, widgets), `lib/theme/summary_colors.dart`, `lib/features/thoughts/screens/thought_detail_screen.dart`, `lib/features/thoughts/widgets/belief_rating_card.dart`, removal of `lib/features/thoughts/widgets/rating_history_sheet.dart`, and mirrored tests. Existing DAO streams (`watchThoughts`, `watchRatings`, `watchForThought`) are enough; no database changes.
- **UI**: yes

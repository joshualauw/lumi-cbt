# Spec Delta

## MODIFIED Requirements

### Requirement: Month navigation scopes the entire Mood summary
The Summary screen SHALL show a top Month chooser (Previous month, formatted month and year label, Next month) defaulting to the current month, with Next month disabled on the current month. Changing the month SHALL reload both the Monthly trend chart and the monthly averages and counts cards.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-038 | Defaults to current month | user opens Summary | the top chooser shows the current month and year and Next month is disabled |
| SU-039 | Step to previous month | user taps Previous month | the month shifts back one month, both the Monthly trend chart and monthly averages and counts reload for that month, and Next month becomes enabled |
| SU-040 | Return to current month | user is on the previous month and taps Next month | the month returns to the current month and Next month becomes disabled |
| SU-042 | Touch targets on month controls | the month navigation bar is shown | Previous month and Next month buttons are each at least 48 high |

### Requirement: Monthly trend chart plots one metric at a time on its native scale across the month
The Mood summary SHALL display a `Monthly trend` card plotting all days of the selected month (`28–31` days) left-to-right with `W1`, `W2`, `W3`, `W4` week-band labels along the bottom axis. It SHALL provide single-select metric chips (`Mood`, `Sleep`, `Movement`, `Eating`) defaulting to `Mood`, plotting only the selected metric on its native vertical axis (`0–5` for Mood; `1–3` for Sleep, Movement, and Eating) with gaps on unlogged days and no tap selection behavior.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-045 | Defaults to Mood on 0–5 axis | user opens Summary in a non-empty month | Monthly trend shows Mood selected with vertical axis ticks 5, 4, 3, 2, 1, 0 and bottom labels W1, W2, W3, W4 |
| SU-046 | Switch to Sleep on 1–3 axis | user taps the Sleep chip | Mood is deselected, Sleep becomes the sole selected chip, and the chart plots Sleep bucket scores on vertical axis ticks 3, 2, 1 |
| SU-047 | Switch to Movement or Eating on 1–3 axis | user taps Movement or Eating | only that metric is plotted on vertical axis ticks 3, 2, 1 |
| SU-048 | Tapping active chip keeps it selected | user taps the already selected chip | that metric remains selected so the chart always has one active metric |
| SU-016 | Gap on unlogged day | Mood is logged on days 1, 2, and 4 of the month but not day 3 | the chart draws a line between day 1 and day 2, leaves a gap across day 3, and draws a point on day 4 |
| SU-017 | Isolated single logged day | Eating is logged only on day 5 of the month and Eating is selected | the chart renders a single standalone point on day 5 with no connecting lines |
| SU-018 | Partial daily basics row | a day has Sleep logged but Movement and Eating unset | Sleep plots a point on that day while Movement and Eating leave gaps when selected |
| SU-019 | Notes-only daily basics row | a day has a Daily basics record with only notes and no sleep, movement, or eating values | none of the Daily basics metrics plot a point on that day |
| SU-049 | Selected metric has no logs in a non-empty month | a month has Mood entries but no Movement logs and user taps Movement | the Monthly trend card shows a calm no-logs message for Movement while keeping the metric chips usable |
| SU-050 | No day-tap readout | user taps anywhere inside the Monthly trend plot | no day highlight or day-detail panel opens |

### Requirement: Empty month state and live reactivity
When a month has no Diary entries and no Daily basics values, the Mood summary SHALL show a calm empty-month state while keeping month navigation active. Any Diary entry or Daily basics change for the viewed month SHALL update the Summary screen automatically.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-034 | Empty month | user views a month with no Diary entries and no Daily basics values | a calm empty-month message is shown and Previous and Next month navigation remains usable |
| SU-035 | Empty month with notes-only basics | a month has only a notes-only Daily basics row and no Diary entries | the month is treated as empty and shows the empty-month state |
| SU-036 | Live update on new entry | user logs a Diary entry or Daily basics for a day in the currently viewed month and returns to Summary | the Monthly trend chart, monthly counts, and averages reflect the new entry automatically |
| SU-037 | Live update on delete | user deletes the only Diary entry in the viewed month and returns to Summary | the Summary screen updates automatically to show the empty-month state |

## REMOVED Requirements

### Requirement: Weekly navigation steps through Monday–Sunday weeks within the selected month
**Reason**: Replaced by the full-month `Monthly trend` (`W1`–`W4`) scoped directly to the top Month chooser.
**Migration**: Remove `selectedSummaryWeekProvider`, `SummaryWeek`, `weekMoodTrendProvider`, and the inner week chevron controls.

### Requirement: Tapping a day on the trend chart inspects that day's real values
**Reason**: Removed per user preference to keep the Monthly trend purely visual without tap-to-inspect behavior.
**Migration**: Remove `SelectedDayPanel` and day-column tap targets from `MoodTrendCard`.

# summary Specification

## Purpose

Lets the user review visual summaries of their Lumi records in one place, starting with Mood combined with Daily basics—month-scoped counts and averages paired with a monthly native-scale trend—so patterns are easy to spot and discuss with their therapist.

## Requirements

### Requirement: Summary screen shows a summary type selector defaulting to Mood
The Summary screen SHALL show a summary type selector with Mood and Thoughts, Mood selected by default, and SHALL show the content of the selected type below the shared Month chooser. The selected type and the chosen thought SHALL be kept while the user stays in the app.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-001 | Opens on Mood | user opens Summary | Mood is shown as the selected summary type and the Mood summary content is displayed |
| SU-002 | Selector is visible | user is on Summary | the summary type selector with Mood and Thoughts is visible near the top of the screen with Mood active |
| SU-051 | Switch to Thoughts | user taps Thoughts | Thoughts becomes the selected type and the Thoughts summary is shown instead of the Mood summary |
| SU-052 | Switch back to Mood | user is on Thoughts and taps Mood | the Mood summary is shown again |
| SU-053 | Selection kept | user chooses a thought, switches to Mood, goes to another area and returns to Summary | the thought and type are as the user left them |

### Requirement: Month navigation scopes the selected summary
The Summary screen SHALL show a top Month chooser (Previous month, formatted month and year label, Next month) defaulting to the current month, with Next month disabled on the current month. Changing the month SHALL reload the selected summary, and the chosen month SHALL stay the same when the user switches between Mood and Thoughts.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-038 | Defaults to current month | user opens Summary | the top chooser shows the current month and year and Next month is disabled |
| SU-039 | Step to previous month | user taps Previous month | the month shifts back one month, the selected summary reloads for that month, and Next month becomes enabled |
| SU-040 | Return to current month | user is on the previous month and taps Next month | the month returns to the current month and Next month becomes disabled |
| SU-042 | Touch targets on month controls | the month navigation bar is shown | Previous month and Next month buttons are each at least 48 high |
| SU-054 | Month kept across types | user steps to November on Mood and taps Thoughts | the Thoughts summary is shown for November |

### Requirement: Sleep hours are bucketed into a three-step score
The Mood summary SHALL group Daily basics sleep hours into three continuous buckets: Good (score 3) for 7.0 to 9.0 hours inclusive, Okay (score 2) for 6.0 up to 7.0 hours (exclusive) or over 9.0 up to 10.0 hours inclusive, and Poor (score 1) for under 6.0 hours or over 10.0 hours.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-010 | Good sleep boundaries | sleep is logged as 7.0 h, 8.0 h, or 9.0 h | each is classified as Good with score 3 |
| SU-011 | Okay sleep boundaries | sleep is logged as 6.0 h, 6.75 h, 9.25 h, or 10.0 h | each is classified as Okay with score 2 |
| SU-012 | Poor sleep boundaries | sleep is logged as 1.0 h, 5.9 h, 10.1 h, or 12.0 h | each is classified as Poor with score 1 |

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

### Requirement: Monthly averages and counts cards show horizontal bars per metric
The Mood summary SHALL show four breakdown cards scoped to the selected month—Mood, Sleep, Movement, and Eating—each displaying the metric's floating-point average (2 decimal places, or em-dash when unlogged) and horizontal bar rows with counts for every category in high-to-low order. Mood average SHALL use the 0–5 scale (Awful 0 to Great 5); Sleep, Movement, and Eating averages SHALL use the 1–3 scale.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-028 | Mood monthly counts and 0–5 average | a month has 2 Great (5), 1 Good (4), and 1 Meh (2) entries | the Mood card shows average 4.00 / 5 and horizontal bar rows Great 2, Good 1, Okay 0, Meh 1, Bad 0, Awful 0 with emojis and labels |
| SU-029 | Sleep monthly counts and average | a month has 3 Good (3), 1 Okay (2), and 1 Poor (1) sleep logs | the Sleep card shows average 2.40 / 3 and horizontal bar rows Good 3, Okay 1, Poor 1 |
| SU-030 | Movement monthly counts and average | a month has 2 Active (3), 1 Light (2), and 0 None (1) logs | the Movement card shows average 2.67 / 3 and horizontal bar rows Active 2, Light 1, None 0 |
| SU-031 | Eating monthly counts and average | a month has 1 Good (3), 2 Okay (2), and 1 Bad (1) logs | the Eating card shows average 2.00 / 3 and horizontal bar rows Good 1, Okay 2, Bad 1 |
| SU-032 | Unlogged days excluded from monthly average | a month has only 2 Mood entries (Okay 3 and Good 4) and the remaining days are unlogged | the Mood average is 3.50 / 5, dividing by 2 rather than the days in the month |
| SU-033 | Metric unlogged in a non-empty month | a month has Mood entries but no Movement logs | the Movement card shows average as em-dash and all three Movement rows show count 0 |

### Requirement: Empty month state and live reactivity
When a month has no Diary entries and no Daily basics values, the Mood summary SHALL show a calm empty-month state while keeping month navigation active. Any Diary entry or Daily basics change for the viewed month SHALL update the Summary screen automatically.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-034 | Empty month | user views a month with no Diary entries and no Daily basics values | a calm empty-month message is shown and Previous and Next month navigation remains usable |
| SU-035 | Empty month with notes-only basics | a month has only a notes-only Daily basics row and no Diary entries | the month is treated as empty and shows the empty-month state |
| SU-036 | Live update on new entry | user logs a Diary entry or Daily basics for a day in the currently viewed month and returns to Summary | the Monthly trend chart, monthly counts, and averages reflect the new entry automatically |
| SU-037 | Live update on delete | user deletes the only Diary entry in the viewed month and returns to Summary | the Summary screen updates automatically to show the empty-month state |

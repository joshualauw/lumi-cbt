# summary Specification

## Purpose

Lets the user review visual summaries of their Lumi records in one place, starting with Mood combined with Daily basics—month-scoped counts and averages paired with a weekly `0–5` alignment trend—so patterns are easy to spot and discuss with their therapist.

## Requirements

### Requirement: Summary screen shows a summary type selector defaulting to Mood
The Summary screen SHALL show a summary type selector with Mood selected by default, so future summary types can be added alongside Mood without changing the screen's structure.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-001 | Opens on Mood | user opens Summary | Mood is shown as the selected summary type and the Mood summary content is displayed |
| SU-002 | Selector is visible | user is on Summary | the summary type selector is visible near the top of the screen with Mood active |

### Requirement: Month navigation scopes statistics and bounds weekly trend selection
The Summary screen SHALL show a top Month chooser (Previous month, formatted month and year label, Next month) defaulting to the current month, with Next month disabled on the current month. Changing the month SHALL reload monthly statistics, reset the weekly trend chooser to the current week (when returning to the current month) or the month's first week (for a past month), and clear any day selection.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-038 | Defaults to current month | user opens Summary | the top chooser shows the current month and year and Next month is disabled |
| SU-039 | Step to previous month | user taps Previous month | the month shifts back one month, monthly averages and counts reload for that month, the weekly chooser resets to that month's first week, and Next month becomes enabled |
| SU-040 | Return to current month | user is on the previous month and taps Next month | the month returns to the current month, Next month becomes disabled, and the weekly chooser selects the current week |
| SU-041 | Month change clears day selection | user has a day selected on the trend chart and taps Previous month | the day selection is cleared |
| SU-042 | Touch targets on month controls | the month navigation bar is shown | Previous month and Next month buttons are each at least 48 high |

### Requirement: Weekly navigation steps through Monday–Sunday weeks within the selected month
The trend chart card SHALL display one Monday–Sunday week at a time from the weeks overlapping the selected month, defaulting to the current week when viewing the current month, with Previous week and Next week buttons and the formatted date range label. Previous week SHALL be disabled on the month's first week, and Next week SHALL be disabled on the current week (in the current month) or the month's last week (in a past month).

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-003 | Defaults to current week | user opens Summary in the current month | the trend chart shows the Monday–Sunday week containing today and Next week is disabled |
| SU-004 | Step to previous week | user taps Previous week while not on the month's first week | the trend chart shifts back 7 days, Next week becomes enabled, and monthly averages and counts remain scoped to the selected month |
| SU-005 | Step back to current week | user is on the previous week in the current month and taps Next week | the trend chart returns to the current week and Next week becomes disabled again |
| SU-006 | Cross-month week label | the displayed week starts in one month and ends in the next | the date range label shows both months clearly (for example, 30 Nov – 6 Dec 2026) |
| SU-007 | Cross-year week label | the displayed week starts in December and ends in January | the date range label shows both years clearly (for example, 28 Dec 2026 – 3 Jan 2027) |
| SU-008 | Switching week clears day selection | user has a day selected on the trend chart and taps Previous week | the day selection is cleared for the newly displayed week |
| SU-009 | Touch targets on week controls | the weekly navigation bar is shown | Previous week and Next week buttons are each at least 48 high |
| SU-043 | Week chooser bounded to selected month | user is on the first week of a month, or on the last week of a past month | Previous week is disabled on the first week, and Next week is disabled on the last week of that past month |

### Requirement: Sleep hours are bucketed into a three-step score
The Mood summary SHALL group Daily basics sleep hours into three buckets: Good (score 3) for 7.0 to 9.0 hours inclusive, Okay (score 2) for 6.0 to 6.5 hours or 9.5 to 10.0 hours inclusive, and Poor (score 1) for under 6.0 hours or over 10.0 hours.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-010 | Good sleep boundaries | sleep is logged as 7.0 h, 8.0 h, or 9.0 h | each is classified as Good with score 3 |
| SU-011 | Okay sleep boundaries | sleep is logged as 6.0 h, 6.5 h, 9.5 h, or 10.0 h | each is classified as Okay with score 2 |
| SU-012 | Poor sleep boundaries | sleep is logged as 1.0 h, 5.5 h, 10.5 h, or 12.0 h | each is classified as Poor with score 1 |

### Requirement: Combined trend chart plots 0–5 normalized Mood and Daily basics with gaps for missing days
The Mood summary SHALL display a 7-day trend chart (Monday through Sunday) plotting Mood, Sleep, Movement, and Eating in four distinct colors on a 0–5 vertical axis (ticks 5, 4, 3, 2, 1, 0). Mood SHALL map directly to 0–5 (Awful 0 through Great 5), and Sleep, Movement, and Eating SHALL map from their 1–3 levels to 0.0, 2.5, and 5.0. Each series SHALL plot points only on days where that metric is logged, connect consecutive logged days, and leave a gap across unlogged days.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-013 | Top alignment at 5.0 | on the same day Mood is Great, Sleep is 8.0 h, Movement is Active, and Eating is Good | all four series plot at 5.0 on that day |
| SU-014 | Bottom alignment at 0.0 | on the same day Mood is Awful, Sleep is 5.0 h, Movement is None, and Eating is Bad | all four series plot at 0.0 on that day |
| SU-015 | Mid alignment at 2.5 | on the same day Sleep is 6.5 h, Movement is Light, and Eating is Okay | all three Daily basics series plot at 2.5 on that day while Mood steps plot at exact integer values 0 through 5 |
| SU-016 | Gap on unlogged day | Mood is logged on Monday, Tuesday, and Thursday but not Wednesday | the chart draws a line between Monday and Tuesday, leaves a gap across Wednesday, and draws a point on Thursday |
| SU-017 | Isolated single logged day | Eating is logged only on Friday in the week | the chart renders a single standalone point for Eating on Friday with no connecting lines |
| SU-018 | Partial daily basics row | a day has Sleep logged but Movement and Eating unset | only Sleep plots a point on that day and Movement and Eating leave gaps |
| SU-019 | Notes-only daily basics row | a day has a Daily basics record with only notes and no sleep, movement, or eating values | none of the Daily basics series plot a point on that day |
| SU-020 | Toggle series visibility | user taps the Sleep filter chip | the Sleep series is hidden on the trend chart while Mood, Movement, and Eating remain plotted and the Sleep counts card below stays visible |
| SU-021 | Re-enable series | user taps the hidden Sleep filter chip again | the Sleep series is plotted on the trend chart again |
| SU-022 | All series toggled off | user toggles all four filter chips off | the chart shows no lines and displays a prompt to enable at least one metric |

### Requirement: Tapping a day on the trend chart inspects that day's real values
Each day column (Monday through Sunday) on the trend chart SHALL be tappable (at least 48 high) and SHALL highlight the selected day and show a detail panel with that day's date and real logged values for Mood, Sleep, Movement, and Eating. Tapping the selected day again SHALL clear the selection.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-023 | Select a logged day | user taps Tuesday on the trend chart where all four metrics were logged | Tuesday is highlighted on the chart and the detail panel shows Tuesday's date, Mood emoji and name, Sleep hours and bucket, Movement label, and Eating label |
| SU-024 | Select a partially logged day | user taps Wednesday where only Mood and Sleep were logged | the detail panel shows Mood and Sleep values and shows an em-dash for Movement and Eating |
| SU-025 | Select an unlogged day | user taps Thursday where nothing was logged | the detail panel shows Thursday's date and indicates no data was logged for that day |
| SU-026 | Switch selected day | user taps Friday while Tuesday is selected | the highlight and detail panel switch immediately to Friday |
| SU-027 | Deselect day | user taps Tuesday again while Tuesday is selected | the highlight and detail panel are cleared |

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

### Requirement: Empty states and live reactivity
When a month has no Diary entries and no Daily basics values, the Mood summary SHALL show a calm empty-month state while keeping month navigation active. When a month has data but the selected week has none, the trend card SHALL show a calm empty-week message while the monthly breakdown cards remain visible. Any Diary entry or Daily basics change for the viewed month or week SHALL update the Summary screen automatically.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-034 | Empty month | user views a month with no Diary entries and no Daily basics values | a calm empty-month message is shown and Previous and Next month navigation remains usable |
| SU-035 | Empty month with notes-only basics | a month has only a notes-only Daily basics row and no Diary entries | the month is treated as empty and shows the empty-month state |
| SU-044 | Empty week inside a non-empty month | a month has entries in other weeks but none in the selected week | the trend card shows a calm empty-week message while week navigation and the monthly breakdown cards remain visible |
| SU-036 | Live update on new entry | user logs a Diary entry or Daily basics for a day in the currently viewed month and returns to Summary | the trend chart (if in the viewed week), monthly counts, and averages reflect the new entry automatically |
| SU-037 | Live update on delete | user deletes the only Diary entry in the viewed month and returns to Summary | the Summary screen updates automatically to show the empty-month state |

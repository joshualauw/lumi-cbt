# thought-summary Specification

## Purpose

Lets the user review, for one thought and one month, how their Belief rating and their Exposure scores moved, as a colored calendar plus bucketed counts and averages, so they can see on recent weeks whether a thought is loosening.

## Requirements

### Requirement: Thoughts summary shows a thought chooser, a heatmap and two cards
When Thoughts is the selected summary type, the Summary screen SHALL show, below the shared Month chooser, a thought chooser, a heatmap card, a Belief rating card and an Exposure card, all for the chosen thought and the chosen month. Changing the month SHALL reload the heatmap and both cards.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-001 | Content | user selects Thoughts while thoughts are saved | below the Month chooser the thought chooser, the heatmap card with its Belief and Exposure chips, the Belief rating card and the Exposure card are shown |
| TS-002 | Month reloads | user taps Previous month | the heatmap and both cards reload for the chosen thought and that month |

### Requirement: The thought chooser orders thoughts by Priority
The thought chooser SHALL list every saved thought, High Priority first, then Medium, then Low, then thoughts with no Priority, newest saved first inside each group. Each row SHALL show the anxious thought and the situation and no Priority label. The first thought in that order SHALL be chosen when Thoughts is first opened and whenever the chosen thought no longer exists. The chooser SHALL be a dropdown field at least 48 high that opens a dropdown menu; choosing an item closes it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-003 | Priority order | thoughts with Low, High and Medium Priority are saved | the list shows the High one, then the Medium one, then the Low one |
| TS-004 | Newest first inside a Priority | two High thoughts are saved on different days | the newer one is listed above the older one |
| TS-005 | No Priority last | a thought saved before Priority existed and a Low one are saved | the Low one is listed above the one with no Priority |
| TS-006 | Default choice | user opens Thoughts for the first time | the first thought in that order is chosen and shown on the chooser |
| TS-007 | Choose another | user opens the chooser and taps an item | the menu closes and the heatmap and both cards show that thought |
| TS-008 | No Priority label | the list is open | no flag, label or text about Priority is shown on any row |
| TS-009 | Chosen thought deleted | the chosen thought is deleted | the first remaining thought in order is chosen |
| TS-010 | Touch target | the thought chooser is shown | it is at least 48 high |

### Requirement: The heatmap shows one month as a calendar of colored days
The heatmap card SHALL show the chosen month as a calendar grid, Monday first, with a weekday header and one cell per day. A Belief chip and an Exposure chip SHALL pick what the cells show, Belief by default, and tapping the chosen chip SHALL keep it chosen. A day with a value SHALL be a cell colored by its bucket and holding the value; a day without one SHALL be a plain neutral cell, and places outside the month SHALL be blank. A cell SHALL NOT react to taps.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-011 | Defaults to Belief | user opens the Thoughts summary | the Belief chip is chosen and the cells show Belief ratings |
| TS-012 | Switch to Exposure | user taps the Exposure chip | Belief is unchosen and the cells show Exposure scores |
| TS-013 | Tapping the chosen chip | user taps the already chosen chip | it stays chosen |
| TS-014 | Monday first | the month is December 2026, which starts on a Tuesday | the weekday header starts with Monday and the first row has one blank place before day 1 |
| TS-015 | Day without a value | the thought has no value on 9 December | the cell for 9 December is neutral and holds no number |
| TS-016 | No tap behavior | user taps a colored cell | nothing opens and nothing is highlighted |
| TS-017 | Chip kept | user has Exposure chosen and changes the month or the thought | Exposure stays chosen |

### Requirement: Belief cells show the day's last rating by band
In Belief, a day's cell SHALL hold the last Belief rating given on that day, from 1 to 10 with a legacy 0 shown as 1, and SHALL be colored by its band using calm Thoughts-summary band colors: muted green for Comfortable (1 to 4), muted yellow for Manageable (5 to 7), and muted red for Unapproachable (8 to 10). The rating given at capture counts as given on the day the thought was saved.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-018 | One rating | a thought is rescored to 4 on 12 December | the cell for 12 December holds 4 and is the Comfortable color |
| TS-019 | Last of several | a thought is rescored to 7 and later the same day to 4 | the cell holds 4, not 7 |
| TS-020 | Capture day | a thought is saved on 3 December with belief 8 | the cell for 3 December holds 8 and is the Unapproachable color |
| TS-021 | Band colors | ratings 5 and 7 and 8 are on three different days | the first two cells are the Manageable color and the third is the Unapproachable color |
| TS-022 | Legacy zero | a legacy rating 0 was given on a day | its cell holds 1 and is the Comfortable color |
| TS-023 | Other months | a rating was given in November | it does not appear in the December heatmap |

### Requirement: Exposure cells show the day's score by one of five buckets
In Exposure, a day's cell SHALL hold the thought's Exposure score for that day, 0 to 10, and SHALL be colored by its bucket: Very rough for 0 to 2, Rough for 3 to 4, Mixed for 5 to 6, Good for 7 to 8, Great for 9 to 10. The five colors SHALL run from a muted red for Very rough to a muted green for Great.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-024 | Score and color | the thought has an Exposure scored 7 on 10 December | the cell for 10 December holds 7 and is the Good color |
| TS-025 | Bucket edges | scores 2, 3, 4, 5, 6, 7, 8, 9 and 10 are on nine different days | they are Very rough, Rough, Rough, Mixed, Mixed, Good, Good, Great and Great |
| TS-026 | Zero | an Exposure is scored 0 | its cell holds 0 and is the Very rough color |
| TS-027 | Only this thought | another thought has an Exposure on 11 December and the chosen one has none | the cell for 11 December is neutral |

### Requirement: Numbers in the heatmap stay quiet
The number in a colored cell SHALL be small and regular weight, and SHALL keep at least 4.5:1 contrast against the cell's color in the Light and Dark themes, so the color stays the main signal.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-028 | Small regular number | a colored cell is shown | its number uses the small label size and regular weight |
| TS-029 | Readable | a colored cell is shown in the Light or Dark theme | the number meets 4.5:1 contrast against the cell's color |

### Requirement: The Belief rating card counts the month's days by band
The Belief rating card SHALL show the average of the day values in the Belief heatmap, to 2 decimal places out of 10 or an em dash when there are none, and one bar row with a count for each band, highest first: Unapproachable (8–10), Manageable (5–7), Comfortable (1–4). Each bar SHALL use its band's heatmap color. A day counts once, by its last rating.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-030 | Counts and average | the month has day values 8, 6, 3 and 3 | the card shows Avg 5.00 / 10 and rows Unapproachable 1, Manageable 1, Comfortable 2 |
| TS-031 | Two ratings in a day | one day has ratings 7 and then 4 | that day counts once, as Comfortable, and the average uses 4 |
| TS-032 | No ratings this month | the thought has no Belief rating in the month | the card shows Avg — and all three rows show 0 |
| TS-033 | Bar colors | the card is shown | each bar has the color of its band in the heatmap |

### Requirement: The Exposure card counts the month's Exposures by bucket
The Exposure card SHALL show the average of the month's Exposure scores of the chosen thought, to 2 decimal places out of 10 or an em dash when there are none, and one bar row with a count for each bucket, highest first: Great (9–10), Good (7–8), Mixed (5–6), Rough (3–4), Very rough (0–2). Each bar SHALL use its bucket's heatmap color.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-034 | Counts and average | the month has Exposure scores 9, 7, 7 and 2 | the card shows Avg 6.25 / 10 and rows Great 1, Good 2, Mixed 0, Rough 0, Very rough 1 |
| TS-035 | No Exposures this month | the thought has no Exposure in the month | the card shows Avg — and all five rows show 0 |
| TS-036 | Bar colors | the card is shown | each bar has the color of its bucket in the heatmap |

### Requirement: An empty month for the thought shows a calm state
When the chosen thought has no Belief rating and no Exposure in the viewed month, the Thoughts summary SHALL show a calm empty state naming the month, keep the Month chooser usable, and offer a button to the month of the thought's latest Belief rating or Exposure. When only one of the two is missing, the heatmap SHALL say so under its chip and the card SHALL show an em dash and zero counts.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-037 | Nothing this month | the chosen thought has no rating and no Exposure in December | a calm empty state for December is shown and Previous and Next month still work |
| TS-038 | Go to latest activity | the thought's latest rating or Exposure is in November and user taps the button | the month changes to November and its heatmap and cards are shown |
| TS-039 | Ratings but no Exposures | the month has a rating and no Exposure and Exposure is chosen | the heatmap says there are no Exposures this month and the Exposure card shows Avg — |
| TS-040 | Exposures but no ratings | the month has an Exposure and no rating and Belief is chosen | the heatmap says there are no ratings this month and the Belief rating card shows Avg — |

### Requirement: With no thoughts the Thoughts summary points to Thoughts
When no thought is saved, the Thoughts summary SHALL show a calm empty state saying that a thought captured in Thoughts will be summarised here, with no thought chooser, heatmap or cards, and the Month chooser SHALL stay usable.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-041 | No thoughts | user selects Thoughts and no thought is saved | the calm empty state is shown with no chooser, heatmap or cards |
| TS-042 | Month still works | the empty state is shown | Previous month still works |

### Requirement: The Thoughts summary updates live
Any Belief rating, Exposure or thought change for the chosen thought SHALL update the Thoughts summary automatically.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-043 | Rescore | the chosen thought is rescored and user returns to Summary | the heatmap cell for today and the Belief rating card reflect the new rating |
| TS-044 | New Exposure | an Exposure is saved for the chosen thought in the viewed month | the Exposure heatmap and card include it |
| TS-045 | Exposure deleted | the only Exposure of the month is deleted | the Exposure heatmap and card show no Exposures this month |

### Requirement: Heatmap cells are read aloud with their meaning
A colored cell SHALL be read by a screen reader as the date, the value out of 10 and its band or bucket name, so color is never the only signal.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TS-046 | Spoken Belief cell | a screen reader reaches a Belief cell of 7 on 5 December | it reads 5 December, 7 out of 10, Manageable |
| TS-047 | Spoken Exposure cell | a screen reader reaches an Exposure cell of 9 on 10 December | it reads 10 December, 9 out of 10, Great |

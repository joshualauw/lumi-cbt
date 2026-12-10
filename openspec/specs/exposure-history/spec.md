# exposure-history Specification

## Purpose

Shows, on a thought, every day it was faced with its score and note, and lets the user jump from one of them to that day in the Diary, so the pattern can be read from the thought itself.

## Requirements

### Requirement: Thought detail lists the thought's exposures
The thought detail SHALL show an Exposures section with the number of exposures, after the belief rating card and before the Exercises. It SHALL list the thought's exposures, newest day first, each with its date as weekday, day, month and year, its score as "n/10" and its note in full when there is one. With none it SHALL say "You have not faced this thought yet. Add an exposure from the Diary."

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-001 | Section position | user opens a thought | the Exposures section is below the belief rating card and above the Exercises |
| EH-002 | Title with count | the thought has three exposures | the title reads Exposures with 3 |
| EH-003 | Row content | an exposure on 8 December 2026 has score 6 and a note | its row shows Tuesday 8 December 2026, 6/10 and the note |
| EH-004 | Newest first | exposures exist on 24 November, 1 December and 8 December | they are listed 8 December, 1 December, 24 November |
| EH-005 | No note | an exposure has no note | its row shows no empty note area |
| EH-006 | None yet | the thought has no exposures | the section says You have not faced this thought yet. Add an exposure from the Diary. |
| EH-007 | Only this thought | another thought has exposures | none of them is listed here |
| EH-008 | Kept current | an exposure is added in the Diary | the section lists it the next time the thought is opened |

### Requirement: An exposure opens its day in the Diary
Tapping an exposure row SHALL open the Diary on that exposure's month with that day selected, so the day's entry and exposures are shown. The Diary item in the bottom bar SHALL be marked selected.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-009 | Jump | user taps the row for 8 December 2026 | the Diary opens on December 2026 with 8 selected and 8 December shown in the panel |
| EH-010 | Exposure visible | the Diary opens from that row | the Exposures card shows that exposure |
| EH-011 | Older month | user taps the row for 24 November 2026 | the Diary opens on November 2026 with 24 selected |
| EH-012 | Bar | the Diary opens from a row | Diary is marked selected in the bottom bar |

### Requirement: The thought detail only shows exposures
The Exposures section SHALL NOT edit or delete exposures, and SHALL NOT show the belief rating. The belief rating card SHALL NOT show exposure scores. Changes are made in the Diary.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-013 | No actions | the Exposures section is shown | no row has an Edit or Delete action |
| EH-014 | Scales kept apart | the thought detail is shown | the belief rating card shows no exposure score and the Exposures section shows no belief rating |

### Requirement: The exposure list scrolls inside the section
The list of exposure rows SHALL be at most about 300 high. With more rows than fit, it SHALL scroll inside the section, with a visible scrollbar, and the Exercises below SHALL stay where they are. A shorter list SHALL be only as tall as its rows.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-017 | Long list stops growing | the thought has eight exposures | the list is no taller than 300 and the Exercises section starts at the same place as with three exposures |
| EH-018 | Short list not padded | the thought has one exposure | the list is only as tall as that row, with no empty space below it |
| EH-019 | Scroll inside | user drags the list upward | the rows beyond the first few come into view, the page does not move, and tapping one opens its day in the Diary |
| EH-020 | Cue that there is more | the list has more rows than fit | a scrollbar is visible and the next row is cut off at the bottom edge |

### Requirement: The Exposures section is accessible
Each exposure row SHALL be one button of at least 48 high, read aloud as its date, its score as "n out of 10", its note and that it opens in the Diary.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| EH-015 | Touch target | the section is shown | each row is a single button at least 48 high |
| EH-016 | Spoken row | a screen reader reaches the row for 8 December with score 6 | it reads Tuesday 8 December 2026, 6 out of 10, the note, and opens in Diary |

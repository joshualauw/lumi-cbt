# diary-calendar Specification

## Purpose

Shows the user's diary as one month calendar, with each day's mood on its cell, so the pattern of how days felt can be seen at a glance and any day opened with a tap.

## Requirements

### Requirement: Diary shows one month as a calendar
The Diary area SHALL be titled "Diary" and SHALL show one month as a grid: a header naming the month and year, a row of weekday letters starting on Monday, and one cell for each day. It SHALL open on the current month with today selected, and the cells before the first day SHALL be blank.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DC-001 | Screen title | user opens Diary | the screen is titled Diary |
| DC-002 | Opens on this month | user opens Diary in December 2026 | the header reads December 2026 and the cells show the days 1 to 31 |
| DC-003 | Today selected | user opens Diary | today's cell is marked selected and today's day is shown in the panel below |
| DC-004 | Week starts on Monday | the grid is shown | the weekday row reads M T W T F S S, from Monday to Sunday |
| DC-005 | Blank leading cells | the grid shows December 2026, which starts on a Tuesday | the Monday cell before the 1st is blank and cannot be tapped |
| DC-006 | Month length | the grid shows February 2028 | it has 29 day cells |

### Requirement: Days show their mood
A day that has an entry SHALL show its mood emoji under its day number. A day without an entry, on or before today, SHALL show its number and a colourless placeholder emoji where the mood would be; days after today SHALL show only their number. Today SHALL be outlined and the selected day SHALL be filled, so the two can be told apart. The mood SHALL never be shown as a number.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DC-007 | Day with an entry | 8 December has the mood Good | its cell shows 8 and the Good emoji |
| DC-008 | Day without an entry | 6 December has no entry | its cell shows 6 and the colourless placeholder emoji, not a mood emoji |
| DC-009 | Today outlined | it is 9 December and another day is selected | the 9 is outlined and not filled |
| DC-010 | Selected filled | user selects 5 December | the 5 is filled and the day selected before is no longer filled |
| DC-011 | Today and selected | today is selected | its cell is both outlined and filled |
| DC-012 | No mood numbers | days have entries | no cell shows a mood as a number |
| DC-034 | No placeholder in the future | today is 9 December | the days 10 to 31 show only their muted number |

### Requirement: Tapping a day selects it
Tapping a day on or before today SHALL select it and show its entry in the panel below the grid. Days after today SHALL be shown muted and SHALL NOT be selectable.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DC-013 | Select a past day | user taps 5 December | the 5 is selected and the panel shows 5 December |
| DC-014 | Future days muted | today is 9 December | the days 10 to 31 are shown muted |
| DC-015 | Future days not selectable | user taps 10 December | nothing changes and the selected day stays the same |
| DC-016 | Select today again | user taps today's cell | today is selected and the panel shows today |

### Requirement: The month can be changed
The header SHALL have a Previous month and a Next month button that move the grid by one month, with no earliest month. Next month SHALL be disabled while the grid shows the current month. Changing the month SHALL keep the selected day, so the panel stays on it. A Today button SHALL show whenever the grid is on another month or another day is selected, and tapping it SHALL show the current month with today selected.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DC-017 | Previous month | user taps Previous month on December 2026 | the grid shows November 2026 with its entries |
| DC-018 | Next month | user taps Next month on November 2026 | the grid shows December 2026 |
| DC-019 | No month after now | the grid shows the current month | Next month is disabled |
| DC-020 | Selection kept | 9 December is selected and user steps to November | the panel still shows 9 December and no cell in the grid is filled |
| DC-021 | No Today button | the grid shows the current month with today selected | no Today button is shown |
| DC-022 | Today button shown | the grid shows another month, or another day is selected | a Today button is shown |
| DC-023 | Today returns | user taps Today | the grid shows the current month, today is selected and the panel shows today |
| DC-024 | Far back | user taps Previous month 24 times | the grid shows the month two years earlier |

### Requirement: The calendar stays current
The calendar SHALL show entries as they are saved, changed and deleted, without the user reopening Diary.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DC-025 | Saved entry appears | user saves an entry for 8 December | the 8 shows its mood emoji when Diary is shown again |
| DC-026 | Changed mood | user changes that mood | the 8 shows the new emoji |
| DC-027 | Deleted entry | user deletes that entry | the 8 shows its number and the placeholder |

### Requirement: The calendar is accessible
Each day cell SHALL be one button of at least 48 wide and 48 high, read aloud as its full date followed by the mood's name, or "no entry", and whether it is selected. Previous month and Next month SHALL each be a labelled button of at least 48 by 48. Muted future days SHALL be read as unavailable.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DC-028 | Touch target | the grid is shown | every selectable day cell is at least 48 wide and 48 high |
| DC-029 | Spoken day with an entry | a screen reader reaches 8 December, mood Good | it reads 8 December 2026, Good |
| DC-030 | Spoken day without an entry | a screen reader reaches 6 December | it reads 6 December 2026, no entry |
| DC-031 | Spoken selection | a screen reader reaches the selected day | it says the day is selected |
| DC-032 | Spoken future day | a screen reader reaches 10 December | it says the day is unavailable |
| DC-035 | Placeholder not spoken | a screen reader reaches 6 December, which has no entry | it reads 6 December 2026, no entry, and does not mention the placeholder |
| DC-033 | Month buttons | the header is shown | Previous month and Next month are labelled buttons of at least 48 by 48 |

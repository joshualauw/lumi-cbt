# positive-goals Specification

## Purpose

Lets the user keep monthly and yearly checklists of positive goals, stepping through individual months and years to set, check off, edit, or delete goals over time.

## Requirements

### Requirement: Positive goals switches between Monthly and Yearly periods
The Positive goals screen SHALL be titled Positive goals with a back arrow and an info button, and SHALL show a Monthly / Yearly selector above a period header with previous and next arrows. Opening the screen SHALL default to Monthly on the current month; switching to Yearly SHALL show the current year. Stepping previous or next SHALL move by one month in Monthly mode or one year in Yearly mode, allowing both past and future periods.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PG-001 | Title bar | user opens Positive goals | the title Positive goals, a back arrow, and an info button are shown |
| PG-002 | Default monthly | user opens Positive goals on 12 December 2026 | Monthly is selected and the period header reads December 2026 |
| PG-003 | Step months | user taps previous then next twice in Monthly mode | the period moves to November 2026, back to December 2026, then to January 2027 |
| PG-004 | Switch to yearly | user selects Yearly on 12 December 2026 | Yearly is selected and the period header reads 2026 |
| PG-005 | Step years | user taps previous then next twice in Yearly mode | the period moves to 2025, back to 2026, then to 2027 |
| PG-006 | Period isolation | a goal exists for December 2026 | stepping to January 2027 or switching to Yearly 2026 does not show that goal |

### Requirement: Each period shows its goal checklist or an empty invitation
For the selected period, the screen SHALL list that period's goals in creation order (oldest first) with a checkbox, the full goal title (never cut off), and an ellipsis menu, plus a subtle completion count (e.g. "2 of 4 done") when goals exist. When the selected period has no goals, it SHALL show an empty invitation naming the period and keep the add button visible.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PG-007 | Empty month | December 2026 has no goals | an empty invitation for December 2026 is shown and the add button is visible |
| PG-008 | Empty year | Yearly 2026 has no goals | an empty invitation for 2026 is shown and the add button is visible |
| PG-009 | Creation order | two goals are added to December 2026 | the first goal appears above the second |
| PG-010 | Full title | a goal title spans several lines | the full title is shown with no ellipsis or clipping |
| PG-011 | Completion count | 2 of 4 goals in December 2026 are checked | the screen shows 2 of 4 done |

### Requirement: Checking off a goal works directly in view mode
Tapping a goal's checkbox SHALL toggle its completed state immediately and persist it without opening a dialog. Checked goals SHALL show a checked box and muted struck-through title while keeping their place in the list.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PG-012 | Check a goal | user taps an unchecked goal's checkbox | the goal becomes checked, its title shows struck through, and the completion count updates |
| PG-013 | Uncheck a goal | user taps a checked goal's checkbox | the goal returns to unchecked and the completion count updates |
| PG-014 | Place kept on toggle | user checks the first of two goals | it stays above the second goal |
| PG-015 | State persists | user checks a goal, steps away, and returns to that period | the goal is still checked |

### Requirement: Add goal opens a single-field dialog
The Positive goals screen SHALL show a floating plus button named Add goal at the bottom right that opens a dialog titled "Add goal" with one Goal field and Cancel and Save. The goal title SHALL be required (spaces only count as empty). Saving SHALL trim the text, add an unchecked goal to the currently selected period, and close the dialog.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PG-016 | Add button | user opens Positive goals | a floating plus button named Add goal is at the bottom right |
| PG-017 | Dialog fields | user taps Add goal | a dialog titled Add goal opens with a Goal field, Cancel, and Save |
| PG-018 | Save goal | user enters a title and taps Save | the dialog closes and the unchecked goal appears in the selected period |
| PG-019 | Title required | user taps Save with the field empty or spaces only | the message Enter a goal is shown, the dialog stays open, and nothing is saved |
| PG-020 | Error clears | user types after the error message is shown | the error message clears |
| PG-021 | Cancel add | user taps Cancel, taps outside, or goes back | the dialog closes and nothing is saved |
| PG-022 | Trimmed | user saves a goal with leading and trailing spaces | the goal is saved without those spaces |

### Requirement: A goal can be edited and deleted
Each goal card SHALL have an ellipsis menu with Edit and Delete (with the app's trash icon). Edit SHALL open the dialog titled "Edit goal" prefilled with the title under the same validation rules, updating the title in place while keeping its checked state and position. Delete SHALL show the app's delete confirmation naming the goal and saying it cannot be undone before removing it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PG-023 | Card menu | user taps a goal's ellipsis button | a menu with Edit and Delete (with trash icon) opens |
| PG-024 | Edit keeps state | user edits a checked goal's title and taps Save | the updated title is shown, the goal stays checked, and it keeps its place |
| PG-025 | Edit validation | user clears the title in Edit goal and taps Save | the message Enter a goal is shown and nothing changes |
| PG-026 | Delete asks first | user chooses Delete | a confirmation names the goal, says it cannot be undone, and offers Cancel and Delete |
| PG-027 | Delete confirmed | user confirms deletion | the goal is removed from the period |
| PG-028 | Delete cancelled | user cancels deletion | the goal stays in the period |

### Requirement: Positive goals are accessible and independent of thoughts
Goals SHALL NOT be tied to any thought. The previous/next arrows, add button, checkboxes, and ellipsis buttons SHALL each be at least 48 by 48 with spoken labels, and each goal row SHALL announce its title and completion state.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PG-029 | Thought deleted | user deletes a thought | Positive goals are unchanged |
| PG-030 | Touch targets and labels | a period holds a goal | the period arrows, add button, checkbox, and menu button are each at least 48 by 48 with spoken labels |

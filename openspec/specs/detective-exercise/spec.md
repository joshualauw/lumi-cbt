# detective-exercise Specification

## Purpose

Lets the user run the Detective exercise on a saved thought: gather clues for and against it, then write a realistic replacement thought. Each thought has one Detective, kept as a living record the user can edit.

## Requirements

### Requirement: Detective form has three parts
The Detective form SHALL show the chosen thought's situation and anxious thought, read-only, above three parts: clues that make the thought feel true, clues that disprove it, and a realistic thought or self-statement. Each clue list SHALL let the user add and remove clues.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-005 | Form parts | the form opens for a thought | the thought is shown, followed by both clue lists and the realistic statement |
| DE-006 | Thought is read-only | the form is open | the situation and the anxious thought cannot be changed there |
| DE-007 | Add a clue | user adds a clue to a list | the clue appears in that list |
| DE-008 | Remove a clue | user removes a clue from a list | the clue is gone from that list |

### Requirement: Realistic statement is required
Detective SHALL NOT be saved without a realistic thought or self-statement. Clues in either list SHALL be optional, and clues left blank SHALL be dropped when saving.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-009 | Statement missing | user saves with the statement empty or only spaces | nothing is saved and a message at the statement says it is required |
| DE-010 | Clues optional | user saves with a statement and no clues | the Detective is saved |
| DE-011 | Blank clue dropped | user saves with a clue line left blank | the blank clue is not saved |

### Requirement: Each thought has one Detective, edited in place
A thought SHALL have at most one Detective. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved values. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Detective.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-012 | First save | user saves a Detective for a thought that has none | the thought now has a Detective |
| DE-013 | Reopen | user chooses a thought that has a Detective | the form opens with its saved clues and statement |
| DE-014 | Save again | user changes the form and saves again | the thought still has one Detective, with the new values |
| DE-015 | Leave unsaved | user changes the form and leaves without saving | the saved Detective keeps its earlier values |
| DE-016 | Thought deleted | user deletes a thought that has a Detective | its Detective is deleted too |

### Requirement: Sheet after saving sends the user back to Thoughts
After a successful save, Detective SHALL show a bottom sheet with a prominent Rescore now button and a Not now text button. The sheet SHALL stay until the user dismisses it. Not now, and dismissing the sheet by any means, SHALL open the Thoughts area. Rescore now SHALL close the sheet and then open the rescore dialog for the thought; cancelling the dialog SHALL open the Thoughts area, and saving it SHALL open that thought's detail page, from which Back opens the Thoughts area.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-017 | Sheet appears | user saves a valid Detective | the bottom sheet is shown |
| DE-018 | Sheet stays | the sheet is shown and the user does nothing | the sheet stays on screen |
| DE-020 | Dismissed | user dismisses the sheet by tapping outside it, swiping it down or going back | the Thoughts area opens |
| DE-029 | Sheet buttons | the sheet is shown | it has a prominent Rescore now button and a Not now text button |
| DE-030 | Not now | user taps Not now | the Thoughts area opens |
| DE-031 | Rescore now | user taps Rescore now | the sheet closes and the rescore dialog opens for the thought, never on top of the sheet |
| DE-032 | Dialog cancelled | user cancels the rescore dialog opened from the sheet | the Thoughts area opens |
| DE-033 | Dialog saved | user saves a changed rating in the dialog opened from the sheet | the thought's detail page opens with the new rating first |
| DE-034 | Back from that detail | user goes back from the detail opened after saving | the Thoughts area opens |

### Requirement: User can delete a thought's Detective
The Detective form SHALL offer Delete only for a thought that already has a Detective. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Detective, never the thought, its belief ratings or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-021 | Delete offered | user opens the form for a thought that has a Detective | a Delete action is shown |
| DE-022 | Not offered when none | user opens the form for a thought with no Detective | no Delete action is shown |
| DE-023 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| DE-024 | Confirmed | user confirms | the Detective is deleted and the form closes |
| DE-025 | Cancelled | user cancels the confirmation | the Detective is kept and the form stays as it was |
| DE-026 | Rest untouched | a Detective is deleted | the thought and its belief ratings are still there |
| DE-027 | Mark gone | a Detective is deleted | the picker no longer marks that thought as done |
| DE-028 | Start over | user opens the form again for that thought | the form is empty |

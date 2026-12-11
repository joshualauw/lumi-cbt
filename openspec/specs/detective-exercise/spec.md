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

### Requirement: Nothing is required to save
Detective SHALL be saved whatever is filled in, including an empty form. The realistic thought and both clue lists SHALL be optional. Clues left blank SHALL be dropped when saving, and a realistic thought of only spaces SHALL be saved as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-010 | Clues optional | user saves with a statement and no clues | the Detective is saved |
| DE-011 | Blank clue dropped | user saves with a clue line left blank | the blank clue is not saved |
| DE-029 | Empty form saves | user saves with nothing filled in | the Detective is saved with no clues and no statement |
| DE-030 | Statement optional | user saves with clues and no statement | the Detective is saved with its clues and no statement |
| DE-031 | Spaces only | user saves with only spaces in the statement | the statement is saved as empty |

### Requirement: View screen shows a saved Detective read only
The Detective view screen SHALL be titled "Detective" with a back arrow, info icon, pencil Edit icon named "Edit Detective", and trash Delete icon in that order. It SHALL show the thought read-only, followed by "Clues that make it feel true" (stacked read-only cards in saved order, or muted "None written yet"), "Clues that disprove it" (stacked read-only cards, or muted "None written yet"), and "A realistic thought" (full text in a read-only card, or muted "Not written yet").

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-035 | App bar actions | user opens a saved Detective | title Detective, back arrow, info icon, pencil icon, and trash icon are shown in that order |
| DE-036 | Full answers | a Detective has clues for both lists and a realistic thought | the view screen shows the thought, stacked read-only cards for each clue list in order, and the realistic thought card |
| DE-037 | Muted empty clue list | a Detective has disproving clues and a statement but no true clues | Clues that make it feel true stays visible with muted None written yet |
| DE-038 | Empty record | a Detective was saved with nothing filled | both clue sections show None written yet and A realistic thought shows Not written yet |
| DE-039 | Edit opens form | user taps the pencil icon on the view screen | the Detective edit screen opens prefilled with the saved clues and statement |
| DE-040 | Missing record closes view | the view screen is opened for a thought with no Detective | it closes and returns to the thought detail |

### Requirement: Each thought has one Detective, edited in place
A thought SHALL have at most one Detective. Saving for a thought that already has one SHALL update it and return to the Detective view screen. Saving a first Detective SHALL replace the edit screen with the Detective view screen so going back returns to the thought detail. Opening the edit screen again SHALL show its saved values. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Detective.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-012 | First save | user saves a Detective for a thought that has none | the thought now has a Detective |
| DE-013 | Reopen | user opens the edit screen for a thought that has a Detective | the form opens with its saved clues and statement |
| DE-014 | Save again | user changes the form and saves again | the thought still has one Detective, with the new values |
| DE-015 | Leave unsaved | user changes the form and leaves without saving | the saved Detective keeps its earlier values |
| DE-016 | Thought deleted | user deletes a thought that has a Detective | its Detective is deleted too |
| DE-041 | First save opens view | user saves a Detective from Not yet attempted | the Detective view screen opens with the saved answers, and going back returns to the thought detail |
| DE-042 | Edit save returns to view | user opens Edit from the Detective view screen, changes an answer, and saves | the Detective view screen is shown with the updated answer |

### Requirement: User can delete a thought's Detective
The Detective view screen SHALL offer Delete as a trash icon in the app bar; the Detective edit screen SHALL NOT offer Delete. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Detective, returning to the thought detail without touching the thought, its belief ratings or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DE-021 | Delete offered on view | user opens the view screen for a thought that has a Detective | a Delete action is shown |
| DE-022 | Not offered on edit | user opens the Detective edit screen | no Delete action is shown |
| DE-023 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| DE-024 | Confirmed | user confirms | the Detective is deleted and the view screen closes to the thought detail |
| DE-025 | Cancelled | user cancels the confirmation | the Detective is kept and the view screen stays as it was |
| DE-026 | Rest untouched | a Detective is deleted | the thought and its belief ratings are still there |
| DE-028 | Start over | user opens the edit screen again for that thought | the form is empty |

# predict-the-outcome-exercise Specification

## Purpose

Lets the user run the Predict the outcome exercise on a saved thought: write what could happen at worst, at best and most likely. Each thought has one Predict the outcome record, kept as a living record the user can edit, to compare with how its exposures really go.

## ADDED Requirements

### Requirement: The form asks three outcome questions
The Predict the outcome form SHALL show the chosen thought's situation and anxious thought, read-only, above three multi-line text fields, each under its question: "What is the worst thing that could happen?", "What is the best thing that could happen?" and "What is most likely to happen?".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PO-001 | Form parts | the form opens for a thought with no Predict the outcome | the thought is shown read-only, then the three questions in that order, each with an empty text field |
| PO-002 | Thought is read-only | the form is open | the situation and the anxious thought cannot be changed there |
| PO-003 | Nothing else asked | the form is open | it has no question about what the user will do if forced into the situation again and no switch or choice boxes |

### Requirement: Nothing is required to save
Predict the outcome SHALL be saved whatever is filled in, including an empty form. Each text SHALL be saved trimmed, and a text of only spaces SHALL be saved as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PO-004 | Empty form saves | user saves with nothing filled in | the Predict the outcome is saved with all three answers empty |
| PO-005 | One part alone | user saves with only the worst answer filled | the Predict the outcome is saved with that answer and the other two empty |
| PO-006 | Trimmed | user saves an answer with spaces around its text | the answer is saved without them |
| PO-007 | Spaces only | user saves an answer of only spaces | that answer is saved as empty |

### Requirement: View screen shows a saved Predict the outcome read only
The Predict the outcome view screen SHALL be titled "Predict the outcome" with a back arrow, info icon, pencil Edit icon named "Edit Predict the outcome", and trash Delete icon in that order. It SHALL show the thought read-only, followed by the three questions in order, each showing its full saved answer in a read-only card or muted "Not written yet" when empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PO-008 | App bar actions | user opens a saved Predict the outcome | title Predict the outcome, back arrow, info icon, pencil icon, and trash icon are shown in that order |
| PO-009 | Full answers | a Predict the outcome has all three answers filled | the view screen shows the thought and all three questions in order, each with its full answer in a read-only card |
| PO-010 | Muted empty parts | a Predict the outcome has only the worst answer filled | the other two headings stay visible with muted Not written yet |
| PO-011 | Empty record | a Predict the outcome was saved with nothing filled | all three headings show muted Not written yet |
| PO-012 | Edit opens form | user taps the pencil icon on the view screen | the Predict the outcome edit screen opens prefilled with the three saved answers |
| PO-013 | Missing record closes view | the view screen is opened for a thought with no Predict the outcome | it closes and returns to the thought detail |

### Requirement: Each thought has one Predict the outcome, edited in place
A thought SHALL have at most one Predict the outcome. Saving for a thought that already has one SHALL update it and return to the Predict the outcome view screen. Saving a first Predict the outcome SHALL replace the edit screen with the Predict the outcome view screen so going back returns to the thought detail. Opening the edit screen again SHALL show its saved answers. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Predict the outcome.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PO-014 | First save | user saves a Predict the outcome for a thought that has none | the thought now has a Predict the outcome |
| PO-015 | Reopen | user opens the edit screen for a thought that has a Predict the outcome | the form opens with its three saved answers |
| PO-016 | Save again | user changes the form and saves again | the thought still has one Predict the outcome, with the new answers |
| PO-017 | Leave unsaved | user changes the form and leaves without saving | the saved Predict the outcome keeps its earlier answers |
| PO-018 | Thought deleted | user deletes a thought that has a Predict the outcome | its Predict the outcome is deleted too |
| PO-019 | First save opens view | user saves a Predict the outcome from Not yet attempted | the Predict the outcome view screen opens with the saved answers, and going back returns to the thought detail |
| PO-020 | Edit save returns to view | user opens Edit from the Predict the outcome view screen, changes an answer, and saves | the Predict the outcome view screen is shown with the updated answer |

### Requirement: User can delete a thought's Predict the outcome
The Predict the outcome view screen SHALL offer Delete as a trash icon in the app bar; the Predict the outcome edit screen SHALL NOT offer Delete. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Predict the outcome, returning to the thought detail without touching the thought, its belief ratings, its exposures or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| PO-021 | Delete offered on view | user opens the view screen for a thought that has a Predict the outcome | a Delete action is shown |
| PO-022 | Not offered on edit | user opens the Predict the outcome edit screen | no Delete action is shown |
| PO-023 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| PO-024 | Confirmed | user confirms | the Predict the outcome is deleted and the view screen closes to the thought detail |
| PO-025 | Cancelled | user cancels the confirmation | the Predict the outcome is kept and the view screen stays as it was |
| PO-026 | Rest untouched | a Predict the outcome is deleted | the thought, its belief ratings, its exposures and its other exercise records are still there |
| PO-027 | Start over | user opens the edit screen again for that thought | the form is empty |

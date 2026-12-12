# brace-yourself-exercise Specification

## Purpose

Lets the user run the Brace yourself exercise on a saved thought: write what they would do if forced into the situation again and what could happen at worst, at best and most likely. Each thought has one Brace yourself, kept as a living record the user can edit, to compare with how its exposures really go.

## Requirements

### Requirement: The form asks what you will do and possible solutions
The Brace yourself form SHALL show the chosen thought's situation and anxious thought, read-only, above "What will you do if you are forced into this situation again?" with a short hint and multi-line text field, followed by "Possible solutions" listing one or more solution cards (each with multi-line fields for solution, pros, and cons, plus a remove button) and an "Add a solution" button.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-001 | Form parts | the form opens for a thought with no Brace yourself | the thought is shown read-only, then the action question with an empty text field, then Possible solutions starting with one empty solution card and an Add a solution button |
| BY-002 | Thought is read-only | the form is open | the situation and the anxious thought cannot be changed there |
| BY-003 | Hint | the form is open | a short hint under the action question suggests something small the user could do or tell themselves |
| BY-004 | Nothing else asked | the form is open | it has no worst, best, or most likely outcome fields and no switch or choice boxes |
| BY-030 | Add solution | user taps Add a solution | another empty solution card with Solution, Pros, and Cons fields is added to the list |
| BY-031 | Remove solution | user taps the remove button on a solution card | that solution card is removed from the form |

### Requirement: Nothing is required to save
Brace yourself SHALL be saved whatever is filled in, including an empty form. Every text SHALL be saved trimmed, a text of only spaces SHALL be saved as empty, and a solution card whose solution, pros, and cons are all empty SHALL be dropped on save.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-005 | Empty form saves | user saves with nothing filled in | the Brace yourself is saved with an empty action and no solutions |
| BY-006 | One part alone | user saves with only the action filled | the Brace yourself is saved with that action and no solutions |
| BY-007 | Trimmed | user saves an answer with spaces around its text | the answer is saved without them |
| BY-008 | Spaces only | user saves an answer or solution card with only spaces | the spaces-only text is saved as empty and an all-blank solution card is dropped |
| BY-032 | Partial solution kept | user saves a solution card with only Pros filled | that solution card is kept with empty solution and cons |

### Requirement: View screen shows a saved Brace yourself read only
The Brace yourself view screen SHALL be titled "Brace yourself" with a back arrow, info icon, pencil Edit icon named "Edit Brace yourself", and trash Delete icon in that order. It SHALL show the thought read-only, followed by the action question and "Possible solutions", showing saved answers in outlined cards or muted "Not written yet" / "None written yet" when empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-022 | App bar actions | user opens a saved Brace yourself | title Brace yourself, back arrow, info icon, pencil icon, and trash icon are shown in that order |
| BY-023 | Full answers | a Brace yourself has an action and two solution cards filled | the view screen shows the thought, the action card, and both solution cards in order with their solution, pros, and cons |
| BY-024 | Muted empty parts | a Brace yourself has only the action filled | Possible solutions shows muted None written yet |
| BY-025 | Empty record | a Brace yourself was saved with nothing filled | the action shows muted Not written yet and Possible solutions shows muted None written yet |
| BY-026 | Edit opens form | user taps the pencil icon on the view screen | the Brace yourself edit screen opens prefilled with the saved action and solution cards |
| BY-027 | Missing record closes view | the view screen is opened for a thought with no Brace yourself | it closes and returns to the thought detail |
| BY-033 | Partial solution view | a saved solution card has solution text and pros, with empty cons | the solution card shows the solution and pros and muted Not written yet for cons |

### Requirement: Each thought has one Brace yourself, edited in place
A thought SHALL have at most one Brace yourself. Saving for a thought that already has one SHALL update it and return to the Brace yourself view screen. Saving a first Brace yourself SHALL replace the edit screen with the Brace yourself view screen so going back returns to the thought detail. Opening the edit screen again SHALL show its saved answers. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Brace yourself.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-009 | First save | user saves a Brace yourself for a thought that has none | the thought now has a Brace yourself |
| BY-010 | Reopen | user opens the edit screen for a thought that has a Brace yourself | the form opens with its saved action and solution cards |
| BY-011 | Save again | user changes the form and saves again | the thought still has one Brace yourself, with the new answers |
| BY-012 | Leave unsaved | user changes the form and leaves without saving | the saved Brace yourself keeps its earlier answers |
| BY-013 | Thought deleted | user deletes a thought that has a Brace yourself | its Brace yourself is deleted too |
| BY-028 | First save opens view | user saves a Brace yourself from Not yet attempted | the Brace yourself view screen opens with the saved answers, and going back returns to the thought detail |
| BY-029 | Edit save returns to view | user opens Edit from the Brace yourself view screen, changes an answer, and saves | the Brace yourself view screen is shown with the updated answer |

### Requirement: User can delete a thought's Brace yourself
The Brace yourself view screen SHALL offer Delete as a trash icon in the app bar; the Brace yourself edit screen SHALL NOT offer Delete. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Brace yourself, returning to the thought detail without touching the thought, its belief ratings, its exposures or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-015 | Delete offered on view | user opens the view screen for a thought that has a Brace yourself | a Delete action is shown |
| BY-016 | Not offered on edit | user opens the Brace yourself edit screen | no Delete action is shown |
| BY-017 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| BY-018 | Confirmed | user confirms | the Brace yourself is deleted and the view screen closes to the thought detail |
| BY-019 | Cancelled | user cancels the confirmation | the Brace yourself is kept and the view screen stays as it was |
| BY-020 | Rest untouched | a Brace yourself is deleted | the thought, its belief ratings, its exposures and its other exercise records are still there |
| BY-021 | Start over | user opens the edit screen again for that thought | the form is empty |

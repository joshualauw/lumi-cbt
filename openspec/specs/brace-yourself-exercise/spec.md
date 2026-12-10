# brace-yourself-exercise Specification

## Purpose

Lets the user run the Brace yourself exercise on a saved thought: write what they would do if forced into the situation again and what could happen at worst, at best and most likely. Each thought has one Brace yourself, kept as a living record the user can edit, to compare with how its exposures really go.

## Requirements

### Requirement: The form asks four questions
The Brace yourself form SHALL show the chosen thought's situation and anxious thought, read-only, above four multi-line text fields, each under its question: "What will you do if you are forced into this situation again?", "What is the worst thing that could happen?", "What is the best thing that could happen?" and "What is most likely to happen?". A short hint under the first question SHALL suggest something small the user could do or tell themselves.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-001 | Form parts | the form opens for a thought with no Brace yourself | the thought is shown read-only, then the four questions in that order, each with an empty text field |
| BY-002 | Thought is read-only | the form is open | the situation and the anxious thought cannot be changed there |
| BY-003 | Hint | the form is open | a short hint under the first question suggests something small the user could do or tell themselves |
| BY-004 | Nothing else asked | the form is open | it has no question about what usually triggers the situation and no switch or choice boxes |

### Requirement: Nothing is required to save
Brace yourself SHALL be saved whatever is filled in, including an empty form. Each text SHALL be saved trimmed, and a text of only spaces SHALL be saved as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-005 | Empty form saves | user saves with nothing filled in | the Brace yourself is saved with all four answers empty |
| BY-006 | One part alone | user saves with only the worst answer filled | the Brace yourself is saved with that answer and the other three empty |
| BY-007 | Trimmed | user saves an answer with spaces around its text | the answer is saved without them |
| BY-008 | Spaces only | user saves an answer of only spaces | that answer is saved as empty |

### Requirement: Each thought has one Brace yourself, edited in place
A thought SHALL have at most one Brace yourself. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved answers. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Brace yourself.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-009 | First save | user saves a Brace yourself for a thought that has none | the thought now has a Brace yourself |
| BY-010 | Reopen | user chooses a thought that has a Brace yourself | the form opens with its four saved answers |
| BY-011 | Save again | user changes the form and saves again | the thought still has one Brace yourself, with the new answers |
| BY-012 | Leave unsaved | user changes the form and leaves without saving | the saved Brace yourself keeps its earlier answers |
| BY-013 | Thought deleted | user deletes a thought that has a Brace yourself | its Brace yourself is deleted too |
| BY-014 | Doneness shown | a thought has a Brace yourself | the Brace yourself picker shows its doneness as m/n done |

### Requirement: User can delete a thought's Brace yourself
The Brace yourself form SHALL offer Delete only for a thought that already has a Brace yourself. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Brace yourself, never the thought, its belief ratings, its exposures or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BY-015 | Delete offered | user opens the form for a thought that has a Brace yourself | a Delete action is shown |
| BY-016 | Not offered when none | user opens the form for a thought with no Brace yourself | no Delete action is shown |
| BY-017 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| BY-018 | Confirmed | user confirms | the Brace yourself is deleted and the form closes |
| BY-019 | Cancelled | user cancels the confirmation | the Brace yourself is kept and the form stays as it was |
| BY-020 | Rest untouched | a Brace yourself is deleted | the thought, its belief ratings, its exposures and its other exercise records are still there |
| BY-021 | Start over | user opens the form again for that thought | the form is empty |

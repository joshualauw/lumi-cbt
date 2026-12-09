# control-check-exercise Specification

## Purpose

Lets the user run the Control check exercise on a saved thought: say how much of it is in their control, why, and what could help them let go of the part that is not. Each thought has one Control check, kept as a living record the user can edit.

## Requirements

### Requirement: Control check form asks how much is in the user's control
The Control check form SHALL show the chosen thought's situation and anxious thought, read-only, above the question "Is this in your control?" and three boxes side by side: In my control, Partly and Outside my control. No box SHALL be chosen when the form opens for a thought with no Control check, and the chosen box SHALL show a green border and highlighted text. Below them SHALL be an optional multi-line "Why?" field.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-001 | Form parts | the form opens for a thought with no Control check | the thought is shown read-only, then the question, the three boxes with none chosen, and the Why field |
| CC-002 | Thought is read-only | the form is open | the situation and the anxious thought cannot be changed there |
| CC-003 | Choose one | user taps Partly | only Partly is chosen, with a green border and highlighted text |
| CC-004 | Change the choice | user taps Outside my control after Partly | only Outside my control is chosen |

### Requirement: Nothing is required to save
Control check SHALL be saved whatever is filled in, including an empty form, so the choice, the Why text and the let-go text are all optional. A text left empty or with only spaces SHALL be saved as empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-006 | Texts optional | user saves with a choice and both texts empty | the Control check is saved |
| CC-007 | Spaces only | user saves with only spaces in the Why field | the Why text is saved as empty |
| CC-026 | Empty form saves | user saves with no box chosen and nothing written | the Control check is saved with no choice and no texts |
| CC-027 | Choice optional | user saves with a Why text and no box chosen | the Control check is saved with that text and no choice |

### Requirement: The let-go field shows only when part of it is out of the user's control
When the choice is Partly or Outside my control, the form SHALL show an optional multi-line field asking "What could help me let go of the part I can't control?". When the choice is In my control, the form SHALL NOT show it, and anything typed in it SHALL NOT be saved.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-008 | Shown for Partly | user chooses Partly | the let-go field is shown |
| CC-009 | Shown for Outside | user chooses Outside my control | the let-go field is shown |
| CC-010 | Hidden for In my control | user chooses In my control, or has chosen nothing | no let-go field is shown |
| CC-011 | Not saved when hidden | user types in the let-go field, changes the choice to In my control and saves | the Control check is saved with no let-go text |
| CC-012 | Saved when shown | user chooses Outside my control, types a let-go text and saves | the Control check is saved with that text |

### Requirement: Each thought has one Control check, edited in place
A thought SHALL have at most one Control check. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved values. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Control check.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-013 | First save | user saves a Control check for a thought that has none | the thought now has a Control check |
| CC-014 | Reopen | user chooses a thought that has a Control check | the form opens with its saved choice and texts |
| CC-015 | Save again | user changes the form and saves again | the thought still has one Control check, with the new values |
| CC-016 | Leave unsaved | user changes the form and leaves without saving | the saved Control check keeps its earlier values |
| CC-017 | Thought deleted | user deletes a thought that has a Control check | its Control check is deleted too |
| CC-018 | Doneness shown | a thought has a Control check | the Control check picker shows its doneness as m/n done |

### Requirement: User can delete a thought's Control check
The Control check form SHALL offer Delete only for a thought that already has a Control check. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Control check, never the thought, its belief ratings or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CC-019 | Delete offered | user opens the form for a thought that has a Control check | a Delete action is shown |
| CC-020 | Not offered when none | user opens the form for a thought with no Control check | no Delete action is shown |
| CC-021 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| CC-022 | Confirmed | user confirms | the Control check is deleted and the form closes |
| CC-023 | Cancelled | user cancels the confirmation | the Control check is kept and the form stays as it was |
| CC-024 | Rest untouched | a Control check is deleted | the thought, its belief ratings and its Detective are still there |
| CC-025 | Start over | user opens the form again for that thought | the form is empty |

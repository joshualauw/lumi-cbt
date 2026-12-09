# things-i-like Specification

## Purpose

Lets the user keep a short list of things they like about themselves, up to ten, to read back whenever they need a reminder, and to change it on a separate screen.

## Requirements

### Requirement: The Things I like screen lists the lines, numbered
The Things I like screen SHALL be titled "Things I like", with a back arrow and a pencil Edit icon in its app bar. Once at least one line is written, it SHALL show ten numbered rows, 1 to 10, in the order the lines were written: a written row shows its text in full, and a row not yet written shows only its number. It SHALL also show how many are written as "n of 10". It SHALL be read only.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TI-001 | Title and pencil | user opens Things I like | the title Things I like, a back arrow and a pencil icon are shown in the app bar |
| TI-002 | Ten numbered rows | three lines are written | rows 1 to 3 show their text and rows 4 to 10 show only their numbers |
| TI-003 | Order written | the user wrote Kind, then Funny, then Patient | row 1 is Kind, row 2 is Funny and row 3 is Patient |
| TI-004 | Counter | three lines are written | 3 of 10 is shown |
| TI-005 | Long line in full | a line is longer than three lines of text | its row shows all of it, with no ellipsis and nothing cut off |
| TI-006 | Read only | user taps a written row | nothing changes and no text field is shown |

### Requirement: Nothing written yet invites a first line
When no line is written, the screen SHALL show the message "You have not written any yet. Write the first thing you like about yourself." and a Start writing button, and SHALL NOT show the ten numbered rows.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TI-007 | Empty message | user opens Things I like with no lines | the message and the Start writing button are shown and no numbered rows are |
| TI-008 | Start writing | user taps Start writing | the edit screen opens |

### Requirement: The edit screen changes the lines
The pencil icon SHALL open an edit screen titled "Edit things I like" with one numbered text field per line, an X to remove each, an Add button and a full-width Save. It SHALL start with the saved lines, or with one empty field when there are none. Save SHALL keep the lines in the order of the fields, drop blank lines and trim the rest, replace what was saved in one step, and return to the Things I like screen. An empty list SHALL be allowed. Leaving without Save SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TI-009 | Edit opens filled | user taps the pencil with two lines written | the edit screen shows two fields with those lines |
| TI-010 | Add a line | user taps Add | a new empty field is added at the end |
| TI-011 | Remove a line | user taps the X on a field | that field is gone and the others keep their order |
| TI-012 | Save | user changes a line, adds one and taps Save | the Things I like screen shows the new lines in the order of the fields |
| TI-013 | Blank dropped | user leaves a field blank and saves | the blank line is not saved |
| TI-014 | Trimmed | user saves a line with spaces around it | it is saved without them |
| TI-015 | Empty list | user removes every line and saves | the empty message is shown |
| TI-016 | Leave without saving | user changes a field and goes back without saving | the lines are as they were |
| TI-017 | Order kept | user saves three lines | reopening shows them in the same order |

### Requirement: No more than ten lines
The edit screen SHALL NOT let the user add a field beyond ten. At ten fields the Add button SHALL be disabled, so no more than ten lines can be added. Removing a field SHALL enable Add again. If lines are restored from a backup beyond ten, all of them SHALL be shown, and Add SHALL stay disabled until there are fewer than ten fields.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TI-018 | Add disabled at ten | the edit screen has ten fields | the Add button is disabled and cannot add an eleventh |
| TI-019 | Remove frees one | user removes a field at ten | the Add button is enabled again |
| TI-020 | Add below ten | the edit screen has nine fields | the Add button is enabled |
| TI-021 | Ten saved | user fills ten fields and saves | all ten lines are stored and Things I like shows 10 of 10 |
| TI-022 | More than ten restored | a backup brought twelve lines | the view lists all twelve and the edit screen shows twelve fields with Add disabled |

### Requirement: The Things I like screens are accessible
Each field SHALL be labelled "Thing" followed by its number, each remove button SHALL be named "Remove thing" followed by its number, the pencil SHALL be named "Edit things I like", and the Save button SHALL be at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TI-023 | Field labels | the edit screen has two fields | they are labelled Thing 1 and Thing 2 |
| TI-024 | Remove names | the edit screen has two fields | the remove buttons are named Remove thing 1 and Remove thing 2 |
| TI-025 | Pencil name | user opens Things I like | the pencil is named Edit things I like |
| TI-026 | Touch targets | the edit screen is shown | the Add, Save and X buttons are each at least 48 high |

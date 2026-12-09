# coping-kit Specification

## Purpose

Lets the user keep a personal list of coping methods, things that help when they feel anxious, each with a short name and what it is, and look after that list over time.

## Requirements

### Requirement: The Coping kit lists coping methods in full
The Coping kit screen SHALL be titled Coping kit, with a back arrow, and SHALL show a card for each coping method, newest first. Each card SHALL show the method's name and, when there are any, its details. Nothing in a card SHALL be cut off: a long name and long details SHALL be shown completely, over as many lines as they need.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CK-001 | Newest first | the kit holds two methods added at different times | the one added later is listed above the other |
| CK-002 | Card content | a method has a name and details | its card shows the name above the details |
| CK-003 | Long details in full | a method's details are longer than ten lines | its card shows all of them, with no ellipsis and nothing cut off |
| CK-004 | Long name in full | a method's name is longer than one line | its card shows the whole name over several lines |
| CK-005 | No details | a method has no details | its card shows the name only and no empty line |
| CK-006 | Title bar | user opens the Coping kit | the title Coping kit and a back arrow are shown |

### Requirement: An empty kit invites a first method
When the kit holds no coping methods, the Coping kit screen SHALL show the message "Your coping kit is empty. Add things that help when you feel anxious." and the button to add a method.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CK-007 | Empty message | user opens a Coping kit with no methods | the message is shown |
| CK-008 | Add still there | user opens a Coping kit with no methods | the add button is shown |
| CK-009 | Message gone | user adds the first method | the message is no longer shown and the method's card is |

### Requirement: Add coping method opens a dialog
The Coping kit screen SHALL show a floating button at its bottom right, named Add coping method, that opens a dialog titled "Add coping method" with a single-line field Coping method, a multi-line field Details, and Cancel and Save. The name SHALL be required, with spaces only counting as empty; the details SHALL be optional. Saving SHALL close the dialog and add the method, saved with its text trimmed.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CK-010 | Add button | user opens the Coping kit | a floating plus button named Add coping method is at the bottom right |
| CK-011 | Dialog | user taps the add button | a dialog titled Add coping method opens with the fields Coping method and Details, and Cancel and Save |
| CK-012 | Save | user enters a name and details and taps Save | the dialog closes and the method is at the top of the list with both |
| CK-013 | Details optional | user enters only a name and taps Save | the method is added with no details |
| CK-014 | Name required | user taps Save with the name empty | the message Name your coping method is shown on that field, the dialog stays open and nothing is saved |
| CK-015 | Spaces only | user enters only spaces as the name and taps Save | the name counts as empty and the same message is shown |
| CK-016 | Error clears | user types in the name field after the message is shown | the message goes away |
| CK-017 | Cancel | user taps Cancel, taps outside the dialog or goes back | the dialog closes and nothing is saved |
| CK-018 | Trimmed | user saves a name and details with spaces around them | the method is saved without those spaces |

### Requirement: A coping method can be edited
Each card SHALL have an ellipsis menu with Edit and Delete. Edit SHALL open the same dialog, titled "Edit coping method", with the method's name and details filled in, under the same rules. Saving SHALL change the method in place, keeping its place in the list.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CK-019 | Card menu | user taps a card's ellipsis button | a menu with Edit and Delete opens |
| CK-020 | Edit prefilled | user chooses Edit | a dialog titled Edit coping method opens with the name and details filled in |
| CK-021 | Save an edit | user changes the details and taps Save | the card shows the new details and the same name |
| CK-022 | Place kept | user edits an older method | it stays where it was in the list |
| CK-023 | Same rules | user clears the name on the edit dialog and taps Save | the message Name your coping method is shown and nothing is changed |
| CK-024 | Cancel edit | user changes the text and cancels | the method is as it was |

### Requirement: A coping method can be deleted
Delete in a card's menu SHALL show the app's delete confirmation, naming the method and saying it cannot be undone, with Cancel and Delete, and the menu's Delete item SHALL show the same trash icon as every other delete. Nothing SHALL be deleted before the user confirms.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CK-025 | Trash in the menu | user opens a card's menu | the Delete item shows the trash icon |
| CK-026 | Asks first | user chooses Delete | a confirmation names the method, says it cannot be undone and offers Cancel and Delete, and nothing is deleted yet |
| CK-027 | Cancelled | user cancels the confirmation | the method is still in the list |
| CK-028 | Confirmed | user confirms | the method is gone from the list |
| CK-029 | Last one | user deletes the only method | the empty message is shown |

### Requirement: Coping methods belong to the kit, not to a thought
A coping method SHALL NOT be tied to any thought. Deleting or editing a thought SHALL NOT change the kit.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CK-030 | Thought deleted | user deletes a thought | the Coping kit is the same as before |

### Requirement: The Coping kit is accessible
The add button and each card's menu button SHALL be at least 48 by 48 with a spoken name, and each card SHALL be read aloud as its name followed by its details.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| CK-031 | Touch targets | the kit holds a method | the add button and the card's menu button are each at least 48 by 48 |
| CK-032 | Spoken names | a screen reader reaches the add button and a card's menu button | it reads Add coping method and Coping method actions |
| CK-033 | Spoken card | a screen reader reaches a card | it reads the name followed by the details |

# delete-actions Specification

## Purpose

Gives every delete in the app one look and one rule, so the user always knows where to find it and is always asked before anything is removed.

## Requirements

### Requirement: Deleting is a trash icon
Wherever a screen lets the user delete something, the app SHALL offer it as a trash icon at the top right of that screen's app bar. A menu that offers Delete SHALL show the same trash icon beside its Delete item. A screen with nothing saved to delete SHALL NOT show the icon. The one exception is Delete everything in Settings, which is not about one item and is a labelled list tile in the Storage section.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DA-001 | Trash on a screen | user opens a screen that has something saved to delete | a trash icon is shown at the top right of its app bar |
| DA-002 | Trash in a menu | user opens a menu that offers Delete | the Delete item shows the same trash icon |
| DA-003 | Nothing to delete | user opens a screen with nothing saved to delete | no trash icon is shown |
| DA-008 | Delete everything is a button | user opens Settings | Delete everything is a labelled list tile in the Storage section and Settings has no trash icon in its app bar |

### Requirement: Every delete asks first
Starting any delete SHALL show a confirmation that names what will be deleted and says it cannot be undone, with Cancel and Delete. Nothing SHALL be deleted before the user confirms, and Cancel SHALL change nothing. The same delete SHALL show the same confirmation whether it is started from the trash icon or from a menu.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DA-004 | Asks first | user starts a delete | a confirmation is shown and nothing is deleted yet |
| DA-005 | Cancelled | user cancels the confirmation | nothing is deleted and the user is where they were |
| DA-006 | Confirmed | user confirms | the item is deleted |
| DA-007 | Same confirmation | user starts the same delete from the trash icon and from a menu | the same confirmation is shown both times |

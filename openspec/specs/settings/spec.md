# settings Specification

## Purpose

Gives the app one place for choices that are about the app and its data rather than about a thought. Its first section, Storage, holds the actions that move or remove the user's data.

## Requirements

### Requirement: Settings opens on a Storage section
The Settings screen SHALL be titled "Settings" and SHALL show a Storage section first, holding three actions in this order: Export data, Import data and Delete everything. Each action SHALL be a plain list tile, not a card, with an icon on the left, its name in the style of an Exercises or Supplements card title and its description in the style of that card's hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-001 | Screen title | user opens Settings | the screen is titled Settings |
| SE-002 | Storage first | user opens Settings | a small Storage label is shown first, above the three tiles |
| SE-003 | Three actions in order | the Storage section is shown | it lists Export data, Import data and Delete everything, in that order, as plain tiles with no card around them |
| SE-004 | Descriptions | the Storage section is shown | Export data reads Export a file that contains your data. This file can be imported back to the app, Import data reads Import your data from a file that was exported by this app. Any existing data will be replaced, and Delete everything reads Delete all thoughts, ratings, exercises, supplements, diary entries and exposures |
| SE-005 | Privacy note | the Storage section is shown | a line says the backup file is not encrypted and should be kept somewhere private |

### Requirement: Delete everything looks like a danger
The Delete everything action SHALL be marked as destructive, using the error colour for its icon and name, so it is not mistaken for the other two actions.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-006 | Error colour | the Storage section is shown | the Delete everything icon and name use the error colour and the other two do not |
| SE-007 | Not colour alone | the Storage section is shown | Export data shows a box with an arrow leaving it, Import data a box with an arrow entering it, and Delete everything a trash can, so none is told apart by colour alone |

### Requirement: Storage actions are accessible
Each action in the Storage section SHALL be one button of at least 48 high, read aloud as its name followed by its description.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-008 | Touch target | the Storage section is shown | each action is a single button at least 48 high |
| SE-009 | Spoken action | a screen reader reaches Import data | it reads Import data followed by its description |
| SE-012 | Tile type | the Storage section is shown | each name has the style of an Exercises card title and each description the style of its hint, in a muted colour, with the same small gap between them |

### Requirement: Storage actions do not overlap
While an export, an import or a delete is running, the three actions SHALL be disabled and a progress indicator SHALL be shown, so a second action cannot start.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-010 | Busy | an import is running | the three actions are disabled and a progress indicator is shown |
| SE-011 | Free again | the running action finishes or fails | the three actions are enabled and the indicator is gone |

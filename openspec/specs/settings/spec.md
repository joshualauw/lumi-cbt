# settings Specification

## Purpose

Gives the app one place for choices that are about the app and its data rather than about a thought. Its first section, Storage, holds the actions that move or remove the user's data.

## Requirements

### Requirement: Settings has an Interface section and a Storage section
The Settings screen SHALL be titled "Settings" and SHALL show an Interface section first, holding the Theme action, and a Storage section second, holding three actions in this order: Export data, Import data and Delete everything. Each action SHALL be a plain list tile, not a card, with an icon on the left, its name in the style of an Exercises or Supplements card title and its description in the style of that card's hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-001 | Screen title | user opens Settings | the screen is titled Settings |
| SE-002 | Sections in order | user opens Settings | a small Interface label is shown first, above the Theme tile, and a small Storage label follows, above the three tiles |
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

### Requirement: The Theme tile shows the current choice
The Interface section SHALL hold one plain list tile named Theme, with a brightness icon on the left and, under the name, the current choice as System default, Light or Dark, in the same styles as the Storage tiles. It SHALL stay usable while an export, an import or a delete is running.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-013 | Fresh install | user opens Settings on a fresh install | the Theme tile shows a brightness icon, the name Theme and the hint System default |
| SE-014 | Hint follows the choice | user chooses Dark | the Theme tile's hint reads Dark |
| SE-015 | Same styles | the Interface and Storage sections are shown | the Theme tile's name and hint have the same styles as a Storage tile's |
| SE-016 | Usable while busy | an import is running | the Theme tile is not disabled |

### Requirement: The Theme tile opens a dialog of three choices
Tapping the Theme tile SHALL open a dialog titled Theme with three single-choice rows in this order: System default, Light and Dark, with the current choice marked. Tapping a row SHALL save that choice, apply it at once and close the dialog. Going back or tapping outside SHALL close the dialog and change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-017 | Dialog content | user taps the Theme tile | a dialog titled Theme lists System default, Light and Dark, in that order |
| SE-018 | Current marked | the choice is Light and the user opens the dialog | Light is marked and the other two are not |
| SE-019 | Choose applies | user taps Dark | the dialog closes, the app turns dark at once and the Theme tile reads Dark |
| SE-020 | Choose the same | user taps the marked row | the dialog closes and nothing changes |
| SE-021 | Back closes | user goes back with the dialog open | the dialog closes and the choice is as it was |
| SE-022 | Outside closes | user taps outside the dialog | the dialog closes and the choice is as it was |

### Requirement: The Theme tile and its dialog are accessible
The Theme tile SHALL be one button of at least 48 high, read aloud as Theme followed by the current choice. Each dialog row SHALL be at least 48 high and read aloud with its name and whether it is selected.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-023 | Touch targets | the Interface section and the dialog are shown | the tile and each row are at least 48 high |
| SE-024 | Spoken tile | a screen reader reaches the Theme tile with the choice System default | it reads Theme, System default |
| SE-025 | Spoken rows | a screen reader reaches the rows with Dark chosen | it reads System default, Light and Dark, and says Dark is selected |

# Spec Delta

## MODIFIED Requirements

### Requirement: Settings has an Interface section and a Storage section
The Settings screen SHALL be titled "Settings" and SHALL show an Interface section first, holding the Theme action, and a Storage section second, holding three actions in this order: Export data, Import data and Delete everything. Each action SHALL be a plain list tile, not a card, with an icon on the left, its name in the style of a Supplements card title and its description in the style of that card's hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-001 | Screen title | user opens Settings | the screen is titled Settings |
| SE-002 | Sections in order | user opens Settings | a small Interface label is shown first, above the Theme tile, and a small Storage label follows, above the three tiles |
| SE-003 | Three actions in order | the Storage section is shown | it lists Export data, Import data and Delete everything, in that order, as plain tiles with no card around them |
| SE-004 | Descriptions | the Storage section is shown | Export data reads Export a file that contains your data. This file can be imported back to the app, Import data reads Import your data from a file that was exported by this app. Any existing data will be replaced, and Delete everything reads Delete all thoughts, ratings, exercises, supplements, diary entries and exposures |
| SE-005 | Privacy note | the Storage section is shown | a line says the backup file is not encrypted and should be kept somewhere private |

### Requirement: Storage actions are accessible
Each action in the Storage section SHALL be one button of at least 48 high, read aloud as its name followed by its description.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-008 | Touch target | the Storage section is shown | each action is a single button at least 48 high |
| SE-009 | Spoken action | a screen reader reaches Import data | it reads Import data followed by its description |
| SE-012 | Tile type | the Storage section is shown | each name has the style of a Supplements card title and each description the style of its hint, in a muted colour, with the same small gap between them |

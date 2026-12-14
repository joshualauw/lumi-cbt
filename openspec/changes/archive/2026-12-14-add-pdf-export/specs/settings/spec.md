# Spec Delta

## MODIFIED Requirements

### Requirement: Settings has an Interface section and a Storage section
The Settings screen SHALL be titled "Settings" and SHALL show an Interface section first, holding the Theme action, a Storage section second, holding four actions in this order: Export data, Export as PDF, Import data and Delete everything, and an About section third. Each action SHALL be a plain list tile, not a card, with an icon on the left, its name in the style of a Supplements card title and its description in the style of that card's hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-001 | Screen title | user opens Settings | the screen is titled Settings |
| SE-002 | Sections in order | user opens Settings | a small Interface label is shown first, above the Theme tile, a small Storage label follows above the four Storage tiles, and a small About label follows below Storage |
| SE-003 | Four actions in order | the Storage section is shown | it lists Export data, Export as PDF, Import data and Delete everything, in that order, as plain tiles with no card around them |
| SE-004 | Descriptions | the Storage section is shown | Export data reads Export a file that contains your data. This file can be imported back to the app, Export as PDF reads Export a readable PDF report of your thoughts, diary and supplements, Import data reads Import your data from a file that was exported by this app. Any existing data will be replaced, and Delete everything reads Delete all thoughts, ratings, exercises, supplements, diary entries, exposures and daily basics |
| SE-005 | Privacy note | the Storage section is shown | a line says exported files are not encrypted and should be kept somewhere private |

### Requirement: Delete everything looks like a danger
The Delete everything action SHALL be marked as destructive, using the error colour for its icon and name, so it is not mistaken for the other three actions.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-006 | Error colour | the Storage section is shown | the Delete everything icon and name use the error colour and the other three do not |
| SE-007 | Not colour alone | the Storage section is shown | Export data shows a box with an arrow leaving it, Export as PDF shows a document icon, Import data a box with an arrow entering it, and Delete everything a trash can, so none is told apart by colour alone |

### Requirement: Storage actions do not overlap
While an export, a PDF export, an import or a delete is running, the four actions SHALL be disabled and a progress indicator SHALL be shown, so a second action cannot start.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-010 | Busy | an import or PDF export is running | the four actions are disabled and a progress indicator is shown |
| SE-011 | Free again | the running action finishes or fails | the four actions are enabled and the indicator is gone |

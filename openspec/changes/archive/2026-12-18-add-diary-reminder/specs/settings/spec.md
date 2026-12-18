# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Settings has an Interface section and a Storage section`
- TO: `### Requirement: Settings lists Interface, Notification, Storage, and About`

## MODIFIED Requirements

### Requirement: Settings lists Interface, Notification, Storage, and About
The Settings screen SHALL be titled "Settings" and SHALL show an Interface section first, holding the Theme action, a Notification section second, holding the Diary reminder tile, a Storage section third, holding three actions in this order: Export data, Import data and Delete everything, and an About section fourth. Each action SHALL be a plain list tile, not a card, with an icon on the left, its name in the style of a Supplements card title and its description in the style of that card's hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-001 | Screen title | user opens Settings | the screen is titled Settings |
| SE-002 | Sections in order | user opens Settings | a small Interface label is shown first, above the Theme tile, a small Notification label follows above the Diary reminder tile, a small Storage label follows above the three Storage tiles, and a small About label follows below Storage |
| SE-003 | Three actions in order | the Storage section is shown | it lists Export data, Import data and Delete everything, in that order, as plain tiles with no card around them |
| SE-004 | Descriptions | the Storage section is shown | Export data reads Export a file that contains your data. This file can be imported back to the app, Import data reads Import your data from a file that was exported by this app. Any existing data will be replaced, and Delete everything reads Delete all thoughts, ratings, exercises, supplements, diary entries and exposures |
| SE-005 | Privacy note | the Storage section is shown | a line says the backup file is not encrypted and should be kept somewhere private |

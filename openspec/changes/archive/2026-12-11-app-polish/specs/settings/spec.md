# Spec Delta

## ADDED Requirements

### Requirement: Settings has an About section showing the app version
Below Storage, Settings SHALL show an "About" section holding one plain list tile named "About Lumi" with an info icon on the left and the app's version ("Version <version>") as its description, in the same styles as the Interface and Storage tiles. The tile SHALL stay usable while an export, import, or delete is running, SHALL be at least 48 high, and SHALL be read aloud as "About Lumi" followed by its version.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-026 | About section order | user opens Settings | a small About label follows Storage, above the About Lumi tile |
| SE-027 | Version subtitle | user opens Settings when the app version is 1.0.0 | the About Lumi tile shows an info icon, the name About Lumi, and the description Version 1.0.0 |
| SE-028 | Usable while busy | an import is running | the About Lumi tile stays enabled |
| SE-029 | Accessible tile | the About section is shown | the About Lumi tile is a single button at least 48 high and read aloud as About Lumi followed by its version |

### Requirement: About Lumi opens a dialog with app details and attribution
Tapping "About Lumi" SHALL open a dialog showing the Lumi app icon, "Lumi CBT", "Version <version>", a short description of the app, and attribution to *CBT Toolbox for Children & Adolescents* (Phifer, Crowder, Elsenraat, Hull; PESI, 2017), with a Close button at least 48 high. Tapping Close, tapping outside, or going back SHALL close the dialog and return to Settings.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-030 | Dialog content | user taps About Lumi | a dialog shows the app icon, Lumi CBT, the version, a short description, the workbook attribution, and a Close button |
| SE-031 | Close button | user taps Close | the dialog closes and Settings is shown |
| SE-032 | Dismiss outside or back | user taps outside the dialog or goes back | the dialog closes and Settings is shown |
| SE-033 | Close button target | the About dialog is open | Close is at least 48 high |

## MODIFIED Requirements

### Requirement: Settings has an Interface section and a Storage section
The Settings screen SHALL be titled "Settings" and SHALL show an Interface section first, holding the Theme action, a Storage section second, holding three actions in this order: Export data, Import data and Delete everything, and an About section third. Each action SHALL be a plain list tile, not a card, with an icon on the left, its name in the style of a Supplements card title and its description in the style of that card's hint.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SE-001 | Screen title | user opens Settings | the screen is titled Settings |
| SE-002 | Sections in order | user opens Settings | a small Interface label is shown first, above the Theme tile, a small Storage label follows above the three Storage tiles, and a small About label follows below Storage |
| SE-003 | Three actions in order | the Storage section is shown | it lists Export data, Import data and Delete everything, in that order, as plain tiles with no card around them |
| SE-004 | Descriptions | the Storage section is shown | Export data reads Export a file that contains your data. This file can be imported back to the app, Import data reads Import your data from a file that was exported by this app. Any existing data will be replaced, and Delete everything reads Delete all thoughts, ratings, exercises, supplements, diary entries and exposures |
| SE-005 | Privacy note | the Storage section is shown | a line says the backup file is not encrypted and should be kept somewhere private |

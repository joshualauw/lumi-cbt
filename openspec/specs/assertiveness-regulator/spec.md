# assertiveness-regulator Specification

## Purpose

Lets the user keep a standalone living map of situations where they tend to be passive, assertive, or aggressive, read back on a view screen and changed on a separate edit screen.

## Requirements

### Requirement: View screen shows three situation sections read only
The screen SHALL be titled "Assertiveness regulator" (wrapping when needed) with a back arrow, info icon, and pencil Edit icon. When at least one situation is saved, it SHALL show three read-only sections in order: "I'm more passive in situations where", "I'm more assertive in situations where", and "I'm more aggressive in situations where". Saved situations SHALL appear in full in the order written; empty sections SHALL stay visible with the muted text "None written yet".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AR-001 | App bar actions | user opens Assertiveness regulator | title Assertiveness regulator, back arrow, info icon, and pencil icon are shown |
| AR-002 | Fixed section order | situations exist across modes | sections appear in order passive, assertive, aggressive with their exact headings |
| AR-003 | Order and full text | two passive situations are saved, one wrapping past three lines | both show in the order written as read-only cards with full text and no ellipsis |
| AR-004 | Muted empty section | passive has items and aggressive has none | the aggressive heading is still shown with muted text None written yet |
| AR-005 | Read only | user taps a saved situation card | nothing changes and no text field opens |

### Requirement: Empty state invites starting
When no situations are saved in any of the three sections, the Assertiveness regulator screen SHALL show the message "You have not written any yet. Map situations where you tend to be passive, assertive, or aggressive." and a Start writing button, and SHALL NOT show any section headings or cards.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AR-006 | Empty message | user opens Assertiveness regulator with no saved situations | the empty message and Start writing button are shown with no section headings |
| AR-007 | Start writing | user taps Start writing | the edit screen opens |

### Requirement: Edit screen changes all three lists
The pencil icon and Start writing SHALL open "Edit assertiveness regulator" with the three sections, each having unlimited text fields (starting with saved items or one blank field), per-field remove X, Add, and a bottom full-width Save button. Save SHALL trim entries, drop blanks, keep order per section, replace all saved situations in one transaction, and return to the view screen. Empty lists SHALL be allowed, and leaving without Save SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AR-008 | Opens prefilled | user taps the pencil with saved situations | each section shows its saved situations as fields and any empty section starts with one blank field |
| AR-009 | Add unlimited items | user taps Add in a section repeatedly past ten items | new empty fields are added with no cap |
| AR-010 | Remove a field | user taps X on a field | that field is removed and remaining fields keep their order |
| AR-011 | Save replaces lists | user edits, adds, and removes items across sections and taps Save | the view screen shows the updated items in order per section |
| AR-012 | Blank dropped and trimmed | user saves a blank field and a field with outer spaces | the blank line is dropped and the other is saved trimmed |
| AR-013 | Save all empty | user clears every section and taps Save | the view screen shows the empty message and Start writing button |
| AR-014 | Leave without saving | user edits fields and navigates back without tapping Save | saved situations remain unchanged |

### Requirement: Assertiveness regulator is standalone and survives backup
Assertiveness regulator entries SHALL NOT be tied to any thought, SHALL survive Backup export, Delete everything, and Backup import intact with their section and order preserved, and SHALL be removed by Delete everything.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AR-015 | Independent of thoughts | user deletes a thought | Assertiveness regulator entries are unchanged |
| AR-016 | Backup round trip | user exports a backup, deletes everything, and imports that backup | all situations return under their exact sections in the same order |
| AR-017 | Delete everything clears it | user runs Delete everything | Assertiveness regulator shows its empty message |

### Requirement: Assertiveness regulator screens are accessible
The pencil icon SHALL be named "Edit assertiveness regulator", each text field SHALL be labelled with its mode and position (for example "Passive situation 1"), each remove button SHALL be named with its mode and position (for example "Remove passive situation 1"), and the pencil, Add, remove X, Start writing, and Save buttons SHALL be at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AR-018 | Spoken labels | edit screen has fields in passive, assertive, and aggressive | fields and remove buttons expose mode-and-number labels and the pencil is named Edit assertiveness regulator |
| AR-019 | Touch targets | view and edit screens are shown | pencil, Start writing, Add, remove X, and Save buttons are each at least 48 high |

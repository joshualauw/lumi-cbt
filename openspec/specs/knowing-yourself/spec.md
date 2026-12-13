# knowing-yourself Specification

## Purpose

Lets the user keep unlimited living lists of things they know about themselves across Good, Neutral, and Bad, read back on a view screen and changed on a separate edit screen.

## Requirements

### Requirement: Knowing yourself screen lists three sections read only
The screen SHALL be titled "Knowing yourself", wrapping to a second line when it does not fit, with a back arrow, an info icon, and a pencil Edit icon in its app bar. When at least one entry is saved, it SHALL show three read-only sections in fixed order: "Good", "Neutral", and "Bad". Saved entries SHALL appear in full in the order written as plain outlined cards without numbers or an item counter; empty sections SHALL stay visible with the muted text "None written yet".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| KY-001 | Title and actions | user opens Knowing yourself | the title Knowing yourself, back arrow, info icon, and pencil icon are shown |
| KY-002 | Fixed section order | entries exist across categories | sections appear in order Good, Neutral, Bad |
| KY-003 | Plain cards in order | Good has Kind then Patient, and Kind wraps past three lines | both show in order as plain outlined cards with full text, no numbers, and no ellipsis |
| KY-004 | Muted empty section | Good has entries and Bad has none | the Bad heading is still shown with muted text None written yet |
| KY-005 | Read only | user taps a saved card | nothing changes and no text field opens |
| KY-006 | Legacy items default to Good | saved items from before the remake have no category | all of them appear under Good in their saved order |

### Requirement: Empty state invites starting
When no entries are saved in any of the three sections, the Knowing yourself screen SHALL show the message "You have not written any yet. Write down what you know about yourself — good, neutral, and bad." and a Start writing button, and SHALL NOT show any section headings or cards.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| KY-007 | Empty message | user opens Knowing yourself with no saved entries | the empty message and Start writing button are shown with no section headings |
| KY-008 | Start writing | user taps Start writing | the Edit knowing yourself screen opens |

### Requirement: Edit screen changes all three lists with no limit
The pencil icon and Start writing SHALL open "Edit knowing yourself" with the three sections ("Good", "Neutral", and "Bad"), each having unlimited text fields (starting with saved items or one blank field), per-field remove X, Add, and a bottom full-width Save button. Save SHALL trim entries, drop blanks, keep order per section, replace all saved entries in one step, and return to the view screen. Empty lists SHALL be allowed, and leaving without Save SHALL change nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| KY-009 | Opens prefilled | user taps the pencil with saved entries in Good and Bad, and none in Neutral | Good and Bad show their saved fields and Neutral starts with one blank field |
| KY-010 | Unlimited items | user taps Add in a section past ten fields | new empty fields are added with no cap |
| KY-011 | Remove a field | user taps X on a field | that field is removed and remaining fields keep their order |
| KY-012 | Save replaces lists | user edits, adds, and removes entries across Good, Neutral, and Bad and taps Save | Knowing yourself shows the updated entries in order per section |
| KY-013 | Blank dropped and trimmed | user saves a blank field and a field with outer spaces | the blank line is dropped and the other is saved trimmed |
| KY-014 | Save all empty | user clears every section and taps Save | Knowing yourself shows the empty message and Start writing button |
| KY-015 | Leave without saving | user edits fields and navigates back without tapping Save | saved entries remain unchanged |

### Requirement: Knowing yourself screens are accessible
The pencil icon SHALL be named "Edit knowing yourself", each text field SHALL be labelled with its section and position (for example "Good 1", "Neutral 1", "Bad 1"), each remove button SHALL be named "Remove" followed by its section and position (for example "Remove good 1"), and the pencil, Start writing, Add, remove X, and Save buttons SHALL be at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| KY-016 | Spoken labels | edit screen has fields in Good, Neutral, and Bad | fields and remove buttons expose section-and-number labels and the pencil is named Edit knowing yourself |
| KY-017 | Touch targets | view and edit screens are shown | pencil, Start writing, Add, remove X, and Save buttons are each at least 48 high |

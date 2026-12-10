# Spec Delta

## MODIFIED Requirements

### Requirement: Work screens have an info icon
The form of every exercise, the Coping kit screen and the Things I like about me screen SHALL show an info icon in the top right of the app bar, to the left of any other action there, named "About" and the exercise's or supplement's name. The Supplements list, the Things I like about me edit screen and every dialog SHALL NOT show it. It SHALL be a button at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| IS-002 | On every form | user opens the form of Control check, Body feelings, Detective and Brace yourself | each app bar shows the info icon |
| IS-003 | Left of Delete | user opens the form of a thought that has a saved record | the info icon is to the left of the Delete icon |
| IS-004 | On the Coping kit | user opens the Coping kit | the app bar shows an info icon named About Coping kit |
| IS-005 | Left of the pencil | user opens Things I like about me | the info icon, named About Things I like about me, is to the left of the pencil |
| IS-007 | Not on the Supplements list | user opens Supplements | the app bar shows no info icon |
| IS-008 | Not on the edit screen or dialogs | user opens the Things I like about me edit screen or a Coping kit dialog | no info icon is shown |
| IS-009 | Touch target | any info icon is shown | it is a single button at least 48 high |

### Requirement: The info icon opens the intro as a bottom sheet
Tapping the info icon SHALL open the intro in a modal bottom sheet over the same screen, without leaving it. The screen underneath SHALL stay as it was, including anything typed in it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| IS-011 | Typing kept | user has typed a clue in the Detective form, opens the sheet and closes it | the clue is still in the form |
| IS-012 | Right intro | user taps the info icon on the Coping kit and then on a Brace yourself form | each sheet is about its own coping kit or exercise |
| IS-027 | Opens as a sheet | user taps the info icon on the Detective form | a bottom sheet opens over the form and the form is still behind it |

### Requirement: The sheet closes and changes nothing
The I understand button SHALL close the sheet. Swiping the sheet down, tapping outside it or going back SHALL close it too, and going back SHALL close only the sheet, not the screen. Closing SHALL change nothing and start nothing. A sheet taller than the screen SHALL scroll.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| IS-019 | I understand | user taps I understand | the sheet closes and the same screen is shown |
| IS-020 | Swipe down | user swipes the sheet down | the sheet closes |
| IS-021 | Tap outside | user taps outside the sheet | the sheet closes |
| IS-022 | Back | user goes back while the sheet is open | the sheet closes and the screen stays |
| IS-024 | Tall content scrolls | the text size is large | the sheet scrolls and I understand can be reached |

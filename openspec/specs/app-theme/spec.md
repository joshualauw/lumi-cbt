# app-theme Specification

## Purpose

Gives the app a light and a dark theme and lets the user choose between them or follow the phone, so the app is comfortable to read in any light and every screen looks like one app.

## Requirements

### Requirement: The app has a light and a dark theme
The app SHALL have a light theme and a dark theme made from the same green seed, with the same shapes, spacing and type. Every screen, dialog and sheet SHALL use the active theme, so none stays light in the dark theme or the other way round.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AT-001 | Both exist | user chooses Dark and then Light | the Diary shows light text on a dark surface in the first and dark text on a light surface in the second |
| AT-002 | Everything follows | the choice is Dark and user opens the Diary, a thought, an exercise form, a bottom sheet and a dialog | each uses the dark surface and light text |
| AT-003 | Same layout | user views the same screen in both themes | its layout, shapes and text sizes are the same |

### Requirement: The choice is System default, Light or Dark
The theme choice SHALL be System default, Light or Dark. Light and Dark SHALL apply whatever the phone's setting is. System default SHALL follow the phone's setting and change with it while the app is open. A fresh install SHALL use System default.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AT-004 | Light on a dark phone | the choice is Light and the phone is in dark mode | the app is light |
| AT-005 | Dark on a light phone | the choice is Dark and the phone is in light mode | the app is dark |
| AT-006 | System follows | the choice is System default, the phone is dark and then switches to light while the app is open | the app is dark and then turns light |
| AT-007 | Fresh install | the app starts for the first time | the choice is System default |

### Requirement: The choice is kept on the phone
The choice SHALL be stored on the phone and SHALL still apply after the app is closed and opened again. A stored value the app does not know SHALL count as System default.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AT-008 | Kept after restart | user chooses Dark, closes the app and opens it again | the app is dark and the Theme tile reads Dark |
| AT-009 | Unknown value | the stored value is something the app does not know | the choice is System default |

### Requirement: The system bars follow the theme
The Android navigation bar SHALL take the bottom bar's color, and its icons SHALL be dark in the light theme and light in the dark theme, so they can always be seen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AT-010 | Light theme | the app is light | the navigation bar's icons are dark |
| AT-011 | Dark theme | the app is dark | the navigation bar's icons are light |

### Requirement: Fixed colors stay readable in both themes
The colors that do not come from the theme, the three belief ring colors and the three priority flag colors, SHALL keep a contrast of at least 3 to 1 against the surfaces they sit on, in both themes.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AT-012 | Belief rings | the belief ring colors are compared with the surface in each theme | every one is at least 3 to 1 |
| AT-013 | Priority flags | the priority flag colors are compared with the surface and the card color in each theme | every one is at least 3 to 1 |

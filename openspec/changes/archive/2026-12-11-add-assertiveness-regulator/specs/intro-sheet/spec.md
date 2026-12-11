# Spec Delta

## MODIFIED Requirements

### Requirement: Work screens have an info icon
The form of every exercise, the Coping kit screen, the Things I like about me screen, the People around me screen, and the Assertiveness regulator screen SHALL show an info icon in the top right of the app bar, to the left of any other action there, named "About" and the exercise's or supplement's name. The Supplements list, the Things I like about me edit screen, the Assertiveness regulator edit screen, and every dialog SHALL NOT show it. It SHALL be a button at least 48 high.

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
| IS-028 | On Assertiveness regulator | user opens Assertiveness regulator | the info icon, named About Assertiveness regulator, is to the left of the pencil |
| IS-029 | Not on Assertiveness edit | user opens Edit assertiveness regulator | no info icon is shown |

### Requirement: The sheet says what it is and what it holds
The sheet SHALL show the icon in a tonal circle, the name as its title, the about text, a section title with its lines, and a full-width button "I understand". For an exercise the section SHALL be "You will write down" with the part labels numbered in order, the same list its doneness counts. For a supplement it SHALL be "You will keep" with what it holds. Both sheets SHALL use the same layout.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| IS-013 | Detective sheet | user opens the Detective sheet | it shows the icon, Detective, what it is, You will write down with its three parts numbered, and I understand |
| IS-014 | Brace yourself sheet | user opens the Brace yourself sheet | it lists its four parts numbered, ending with What is most likely |
| IS-015 | Every exercise matches its parts | user opens the sheet of any exercise | it lists exactly that exercise's part labels, numbered in order |
| IS-016 | Coping kit sheet | user opens the Coping kit sheet | it shows the icon, Coping kit, what a coping kit is, You will keep and that it holds coping methods, each a short name and what it is |
| IS-017 | Things I like about me sheet | user opens its sheet | it is titled Things I like about me, says what it is and that it holds up to ten lines |
| IS-018 | Same layout | user opens an exercise sheet and a supplement sheet | both use the same layout: icon circle, title, about text, a section, and a full-width button |
| IS-030 | Assertiveness regulator sheet | user opens the Assertiveness regulator sheet | it shows the tune icon, Assertiveness regulator, what it is, You will keep with its three situation lists, and I understand |

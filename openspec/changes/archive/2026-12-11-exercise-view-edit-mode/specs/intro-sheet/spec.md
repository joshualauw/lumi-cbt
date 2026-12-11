# Spec Delta

## MODIFIED Requirements

### Requirement: Work screens have an info icon
The view screen and edit screen of every exercise, the Coping kit screen, the Things I like about me screen, the People around me screen, and the Assertiveness regulator screen SHALL show an info icon in the top right of the app bar, to the left of any other action there, named "About" and the exercise's or supplement's name. The Supplements list, the Things I like about me edit screen, the Assertiveness regulator edit screen, and every dialog SHALL NOT show it. It SHALL be a button at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| IS-002 | On every exercise edit screen | user opens the edit screen of Control check, Body feelings, Detective and Brace yourself | each app bar shows the info icon |
| IS-003 | Left of Edit and Delete | user opens the view screen of a thought that has a saved exercise record | the info icon is to the left of the pencil Edit icon and the trash Delete icon |
| IS-004 | On the Coping kit | user opens the Coping kit | the app bar shows an info icon named About Coping kit |
| IS-005 | Left of the pencil | user opens Things I like about me | the info icon, named About Things I like about me, is to the left of the pencil |
| IS-007 | Not on the Supplements list | user opens Supplements | the app bar shows no info icon |
| IS-008 | Not on supplement edit screens or dialogs | user opens the Things I like about me edit screen or a Coping kit dialog | no info icon is shown |
| IS-009 | Touch target | any info icon is shown | it is a single button at least 48 high |
| IS-028 | On Assertiveness regulator | user opens Assertiveness regulator | the info icon, named About Assertiveness regulator, is to the left of the pencil |
| IS-029 | Not on Assertiveness edit | user opens Edit assertiveness regulator | no info icon is shown |
| IS-031 | On every exercise view screen | user opens the view screen of Control check, Body feelings, Detective and Brace yourself | each app bar shows the info icon |

# Spec Delta

## MODIFIED Requirements

### Requirement: Work screens have an info icon
The view screen and edit screen of every exercise, the Diary screen, the Thoughts screen, the Supplements list, the Summary screen, the Coping kit screen, the Knowing yourself screen, the People around me screen, and the Assertiveness regulator screen SHALL show an info icon named "About" and the screen's, exercise's, or supplement's name. On screens with an app bar, it SHALL sit in the top right of the app bar, to the left of any other action there. On the Thoughts screen, it SHALL sit to the right of the sort icon in the search and sort bar. The Edit knowing yourself screen, the Assertiveness regulator edit screen, and every dialog SHALL NOT show it. It SHALL be a button at least 48 high.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| IS-002 | On every exercise edit screen | user opens the edit screen of Control check, Body feelings, Detective, Predict the outcome and Brace yourself | each app bar shows the info icon |
| IS-003 | Left of Edit and Delete | user opens the view screen of a thought that has a saved exercise record | the info icon is to the left of the pencil Edit icon and the trash Delete icon |
| IS-004 | On the Coping kit | user opens the Coping kit | the app bar shows an info icon named About Coping kit |
| IS-005 | Left of the pencil | user opens Knowing yourself | the info icon, named About Knowing yourself, is to the left of the pencil |
| IS-008 | Not on supplement edit screens or dialogs | user opens the Edit knowing yourself screen or a Coping kit dialog | no info icon is shown |
| IS-009 | Touch target | any info icon is shown | it is a single button at least 48 high |
| IS-028 | On Assertiveness regulator | user opens Assertiveness regulator | the info icon, named About Assertiveness regulator, is to the left of the pencil |
| IS-029 | Not on Assertiveness edit | user opens Edit assertiveness regulator | no info icon is shown |
| IS-031 | On every exercise view screen | user opens the view screen of Control check, Body feelings, Detective, Predict the outcome and Brace yourself | each app bar shows the info icon |
| IS-032 | On Diary | user opens Diary | the app bar shows an info icon named About Diary |
| IS-033 | On Thoughts beside sort | user opens Thoughts | the info icon, named About Thoughts, is to the right of the sort icon in the search and sort bar |
| IS-034 | On Supplements | user opens Supplements | the app bar shows an info icon named About Supplements |
| IS-039 | On Summary | user opens Summary | the app bar shows an info icon named About Summary |

### Requirement: The sheet says what it is and what it holds
The sheet SHALL show the icon in a tonal circle, the name as its title, the about text, a section title with its lines, and a full-width button "I understand". For an exercise the section SHALL be "You will write down" with the part labels numbered in order, the same list its doneness counts. For a supplement it SHALL be "You will keep" with what it holds. For Diary, Thoughts, Supplements, and Summary it SHALL be "What's here" with what each screen holds. All sheets SHALL use the same layout.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| IS-013 | Detective sheet | user opens the Detective sheet | it shows the icon, Detective, what it is, You will write down with its three parts numbered, and I understand |
| IS-014 | Brace yourself sheet | user opens the Brace yourself sheet | it lists its two parts numbered, ending with Possible solutions |
| IS-015 | Every exercise matches its parts | user opens the sheet of any exercise | it lists exactly that exercise's part labels, numbered in order |
| IS-016 | Coping kit sheet | user opens the Coping kit sheet | it shows the icon, Coping kit, what a coping kit is, You will keep and that it holds coping methods, each a short name and what it is |
| IS-017 | Knowing yourself sheet | user opens its sheet | it is titled Knowing yourself, says what it is and that it holds Good, Neutral, and Bad lists |
| IS-018 | Same layout | user opens an exercise sheet and a supplement sheet | both use the same layout: icon circle, title, about text, a section, and a full-width button |
| IS-030 | Assertiveness regulator sheet | user opens the Assertiveness regulator sheet | it shows the tune icon, Assertiveness regulator, what it is, You will keep with its three situation lists, and I understand |
| IS-035 | Diary sheet | user opens the Diary sheet | it shows the Diary icon, Diary, what it is, What's here with its sections, and I understand |
| IS-036 | Thoughts sheet | user opens the Thoughts sheet | it shows the Thoughts icon, Thoughts, what it is, What's here with its sections, and I understand |
| IS-037 | Supplements sheet | user opens the Supplements sheet | it shows the Supplements icon, Supplements, what it is, What's here with a single generic sentence (not a per-supplement list), and I understand |
| IS-038 | Predict the outcome sheet | user opens the Predict the outcome sheet | it lists its three parts numbered, ending with What is most likely |
| IS-040 | Summary sheet | user opens the Summary sheet | it shows the Summary icon, Summary, what it is, What's here describing the monthly and weekly summaries, and I understand |

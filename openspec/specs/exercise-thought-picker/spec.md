# exercise-thought-picker Specification

## Purpose

Lets the user choose, or create on the spot, the thought an exercise will run on. It is the same for every exercise, so a new exercise gets it without new rules.

## Requirements

### Requirement: User picks a thought for an exercise
Starting an exercise SHALL show a dropdown of every saved thought. Each option SHALL show the situation and the anxious thought, shortened. An option for a thought that already has this exercise saved SHALL also show an icon and its doneness as "m/n done", such as "3/4 done", and nothing else about its parts. Choosing a thought SHALL open that exercise's form for it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ET-001 | Option content | the dropdown is open | each option shows the situation and the anxious thought, shortened |
| ET-002 | Doneness label | a thought already has this exercise saved | its option shows an icon and its doneness as m/n done, and not the exercise's name |
| ET-003 | Choose | user chooses a thought | the form of this exercise opens for that thought |
| ET-017 | Partly done | a thought has 3 of the 4 parts of this exercise filled | its option reads 3/4 done with an outlined check icon |
| ET-018 | Fully done | a thought has every part of this exercise filled | its option reads 4/4 done with a filled check icon |
| ET-019 | Empty record | a thought has this exercise saved with nothing filled | its option reads 0/4 done |
| ET-020 | No record | a thought has no record of this exercise | its option shows no doneness label and no icon |
| ET-021 | Names not shown | a thought's option shows its doneness | it shows no part name, only the count |

### Requirement: Thoughts not fully done come first
The dropdown SHALL list thoughts that are not fully done for this exercise first, newest first by when they happened, and then thoughts that are fully done, newest first by when they happened. Whether a thought is fully done SHALL outrank how new it is. A thought with some parts filled is not fully done.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ET-004 | Newest first | two thoughts that are not fully done happened at different times | the one that happened later is listed above the other |
| ET-005 | Fully done goes below | a newer thought is fully done for this exercise and an older one is not | the older thought is listed above the newer one |
| ET-006 | Fully done newest first | two thoughts that are fully done happened at different times | the one that happened later is listed above the other, below every thought not fully done |
| ET-007 | Moves down once complete | user fills the last part of this exercise on a thought and returns to the dropdown | that thought is now listed among the fully done thoughts |
| ET-016 | Order follows when it happened | a thought saved later happened earlier than another thought not fully done | it is listed below that thought |
| ET-022 | Partly done stays up | a thought has this exercise partly filled and another thought is fully done | the partly done thought is listed above the fully done one, whichever is newer |

### Requirement: User can create a thought from the picker
Below the dropdown the picker SHALL show a Create new thought button. Choosing it SHALL reveal, in place, a form with the same fields, rating slider, Save button and rules as capturing a thought, while the dropdown stays visible and the button reads Cancel. Saving SHALL create the thought exactly as capture does and open this exercise's form for it. Cancel SHALL hide the form and save nothing.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ET-008 | Button below the dropdown | user opens the picker with saved thoughts | a Create new thought button is shown below the dropdown |
| ET-009 | Form revealed | user chooses Create new thought | the situation, anxious thought, rating slider and Save are shown on the same screen, the dropdown is still shown and the button reads Cancel |
| ET-010 | Cancel | user chooses Cancel while the form is open | the form is hidden and nothing is saved |
| ET-011 | Save | user fills in the form, sets a rating and saves | the thought is saved and this exercise's form opens for it |
| ET-012 | Same rules as capture | user saves with the situation or anxious thought empty, or no rating chosen | an error is shown as on capture and nothing is saved |
| ET-013 | Back to the picker | user goes back from the exercise form of a thought created here | the picker is shown with the form hidden, and the new thought is listed without a doneness label |

### Requirement: Picker with no saved thoughts opens the form
When no thoughts are saved, the picker SHALL show the new-thought form already open, with no dropdown and no Cancel button, because there is nothing to choose.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ET-014 | Nothing saved yet | user opens the picker with no saved thoughts | the form is already open, with no dropdown and no Cancel button |
| ET-015 | First thought saved | user saves their first thought here and goes back from the exercise form | the picker shows the dropdown with that thought in it, and the form is hidden |

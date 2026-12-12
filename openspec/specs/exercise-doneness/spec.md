# exercise-doneness Specification

## Purpose

Tells how far along a saved exercise is: which of its named parts are filled, and so how many are done out of how many apply. It lets an exercise be saved half finished and picked up later, and it names each part so later screens can say what is missing.

## Requirements

### Requirement: Each exercise has named parts
Each exercise SHALL have an ordered list of named parts. A part SHALL have a stable key and a label. The intro sheet of the exercise SHALL show the labels of the same list, in the same order, so the two never differ.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-001 | Detective parts | Detective's parts are listed | they are: Clues that make it feel true, Clues that disprove it, A realistic thought |
| ED-002 | Control check parts | Control check's parts are listed | they are: Whether it is in your control, Why you think so, What could help you let go of the part you cannot control |
| ED-003 | Body feelings parts | Body feelings' parts are listed | they are: Where you feel it, What it feels like, How strong it is |
| ED-004 | Brace yourself parts | Brace yourself's parts are listed | they are: What you will do, Possible solutions |
| ED-005 | Intro matches | user opens any exercise's intro sheet | it lists exactly that exercise's part labels, numbered in order |
| ED-035 | Predict the outcome parts | Predict the outcome's parts are listed | they are: The worst that could happen, The best that could happen, What is most likely |

### Requirement: Doneness is the filled parts out of the parts that apply
The doneness of a saved exercise SHALL be the number of its parts that are filled out of the number of parts that apply, written m/n. A part that does not apply SHALL count in neither number. Text of only spaces SHALL count as empty. An exercise with no saved record SHALL have no doneness.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-006 | Nothing filled | a record is saved with no part filled | its doneness is 0 of n, not complete |
| ED-007 | Some filled | a Detective is saved with one clue that disproves, no clue that makes it feel true, and a statement | its doneness is 2 of 3 and Clues that make it feel true is the part missing |
| ED-008 | All filled | every part that applies is filled | its doneness is n of n and it is complete |
| ED-009 | Spaces only | a text part holds only spaces | that part counts as empty |
| ED-010 | Malformed record | a saved record cannot be read | its doneness is 0 of n and no part is filled |
| ED-011 | No record | a thought has no record for the exercise | the exercise has no doneness for that thought, not 0 of n |

### Requirement: Detective counts its clues and its statement
In Detective, each clue list SHALL be filled when it holds at least one clue with text, and the realistic thought SHALL be filled when it has text.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-012 | One clue is enough | a Detective has one clue that makes it feel true | Clues that make it feel true is filled |
| ED-013 | Empty list | a Detective has no clue that disproves it | Clues that disprove it is missing |
| ED-014 | Statement | a Detective has a realistic thought written | A realistic thought is filled |

### Requirement: Control check counts its let-go only when it applies
In Control check, the choice SHALL be filled once one is made, and Why you think so once it has text. What could help you let go SHALL apply unless the choice is In my control, and SHALL be filled when it has text. While In my control is chosen it SHALL count in neither number.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-015 | Let-go applies | a Control check has Partly chosen | three parts apply |
| ED-016 | Let-go drops out | a Control check has In my control chosen | two parts apply and the let-go part is not applicable |
| ED-017 | No choice yet | a Control check is saved with no choice | three parts apply and none is filled |
| ED-018 | Complete in my control | In my control is chosen and Why has text | its doneness is 2 of 2 and it is complete |

### Requirement: Body feelings counts places, their text and the strength
In Body feelings, Where you feel it SHALL be filled when at least one place is chosen, What it feels like when any chosen place has text, and How strong it is when a strength is chosen.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-019 | Place only | a Body feelings has Head chosen and no text | its doneness is 1 of 3 |
| ED-020 | Any text counts | Head and Chest are chosen and only Chest has text | What it feels like is filled |
| ED-021 | Strength | a strength is chosen | How strong it is is filled |

### Requirement: Doneness follows the saved answers
Doneness SHALL always come from the answers currently saved. Saving new answers SHALL change it at once, and deleting the exercise's record SHALL remove it.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-026 | Fill another part | user fills one more part and saves | the doneness goes up by one |
| ED-027 | Clear a part | user empties a filled part and saves | the doneness goes down by one |
| ED-028 | Record deleted | user deletes the exercise's record | the thought has no doneness for that exercise |

### Requirement: The state of each part is known
For a saved exercise, Lumi SHALL be able to tell, for every part in order, whether it is filled, missing or not applicable, and not only how many are filled. No screen SHALL show these states by part name.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-029 | Each part's state | a Detective is saved with only a realistic thought | its parts read, in order: missing, missing, filled |
| ED-030 | Not applicable state | a Control check has In my control chosen | the let-go part reads not applicable |
| ED-031 | Names not shown | any screen shows a doneness | it shows the count only and no part name |

### Requirement: Brace yourself counts each answer that has text
In Brace yourself, What you will do SHALL be filled when the action has text, and Possible solutions SHALL be filled when at least one solution card has text in its solution, pros, or cons. Both parts SHALL always apply.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-032 | One part filled | a Brace yourself has only the action filled | its doneness is 1 of 2 |
| ED-033 | Both parts filled | the action and at least one solution card have text | its doneness is 2 of 2 and it is complete |
| ED-034 | Spaces only | a solution card has only spaces in solution, pros, and cons | Possible solutions is missing |

### Requirement: Predict the outcome counts each answer that has text
In Predict the outcome, The worst that could happen, The best that could happen and What is most likely SHALL each be filled when they have text. All three parts SHALL always apply.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-036 | Two answers | a Predict the outcome has only the worst and the best answers filled | its doneness is 2 of 3 |
| ED-037 | All three | all three answers have text | its doneness is 3 of 3 and it is complete |
| ED-038 | Spaces only | the worst answer is only spaces | The worst that could happen is missing |

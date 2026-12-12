# Spec Delta

## ADDED Requirements

### Requirement: Predict the outcome counts each answer that has text
In Predict the outcome, The worst that could happen, The best that could happen and What is most likely SHALL each be filled when they have text. All three parts SHALL always apply.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-036 | Two answers | a Predict the outcome has only the worst and the best answers filled | its doneness is 2 of 3 |
| ED-037 | All three | all three answers have text | its doneness is 3 of 3 and it is complete |
| ED-038 | Spaces only | the worst answer is only spaces | The worst that could happen is missing |

## MODIFIED Requirements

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

### Requirement: Brace yourself counts each answer that has text
In Brace yourself, What you will do SHALL be filled when the action has text, and Possible solutions SHALL be filled when at least one solution card has text in its solution, pros, or cons. Both parts SHALL always apply.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-032 | One part filled | a Brace yourself has only the action filled | its doneness is 1 of 2 |
| ED-033 | Both parts filled | the action and at least one solution card have text | its doneness is 2 of 2 and it is complete |
| ED-034 | Spaces only | a solution card has only spaces in solution, pros, and cons | Possible solutions is missing |

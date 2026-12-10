# Spec Delta

## MODIFIED Requirements

### Requirement: Each exercise has named parts
Each exercise SHALL have an ordered list of named parts. A part SHALL have a stable key and a label. The intro page of the exercise SHALL show the labels of the same list, in the same order, so the two never differ.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-001 | Detective parts | Detective's parts are listed | they are: Clues that make it feel true, Clues that disprove it, A realistic thought |
| ED-002 | Control check parts | Control check's parts are listed | they are: Whether it is in your control, Why you think so, What could help you let go of the part you cannot control |
| ED-003 | Body feelings parts | Body feelings' parts are listed | they are: Where you feel it, What it feels like, How strong it is |
| ED-004 | Brace yourself parts | Brace yourself's parts are listed | they are: What you will do, The worst that could happen, The best that could happen, What is most likely |
| ED-005 | Intro matches | user opens any exercise's intro | it lists exactly that exercise's part labels, numbered in order |

## REMOVED Requirements

### Requirement: Predict and test counts its result only while I tested it is on
**Reason**: Predict and test is removed, and Brace yourself has no result or switch to count.
**Migration**: Brace yourself's parts are counted by the requirement below.

## ADDED Requirements

### Requirement: Brace yourself counts each answer that has text
In Brace yourself, What you will do, The worst that could happen, The best that could happen and What is most likely SHALL each be filled when they have text. All four parts SHALL always apply.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| ED-032 | Two answers | a Brace yourself has only the worst and the best answers filled | its doneness is 2 of 4 |
| ED-033 | All four | all four answers have text | its doneness is 4 of 4 and it is complete |
| ED-034 | Spaces only | the worst answer is only spaces | The worst that could happen is missing |

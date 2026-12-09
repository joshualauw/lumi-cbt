# body-feelings-exercise Specification

## Purpose

Lets the user run the Body feelings exercise on a saved thought: say where in the body the thought is felt and, in their own words, what it feels like there. Each thought has one Body feelings, kept as a living record the user can edit.

## Requirements

### Requirement: The form asks where the user feels the thought
The Body feelings form SHALL show the chosen thought's situation and anxious thought, read-only, above the question "Where do you feel it?" and a wrapped group of pills: Head, Throat, Chest, Stomach, Hands, Legs and All over. None SHALL be chosen when the form opens for a thought with no Body feelings, several MAY be chosen, and a chosen pill SHALL show a green border and highlighted text.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-001 | Form parts | the form opens for a thought with no Body feelings | the thought is shown read-only, then the question, the seven pills with none chosen, and the strength question |
| BF-002 | Thought is read-only | the form is open | the situation and the anxious thought cannot be changed there |
| BF-003 | Choose several places | user taps Head and then Chest | both are chosen, each with a green border and highlighted text |
| BF-004 | Unchoose a place | user taps a chosen place again | it is no longer chosen |

### Requirement: Each chosen place has its own text
For each chosen place, the form SHALL show one multi-line text field, labelled with the place in a sentence start: "Head feels", "Throat feels", "Chest feels", "Stomach feels", "Hands feel", "Legs feel" and "All over, it feels". The text is the user's own words, it SHALL be optional, and it SHALL be saved trimmed, with text of only spaces saved as empty. Fields SHALL show in the order of the places row.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-007 | Field appears | user chooses Chest | a text field labelled "Chest feels" appears |
| BF-010 | Grammar | user chooses Hands and then All over | the fields are labelled "Hands feel" and "All over, it feels" |
| BF-012 | Field removed | user unchooses a place | its text field is gone |
| BF-013 | Text optional | user saves with a place chosen and its text empty | the Body feelings is saved |
| BF-014 | Not saved when unchosen | user types in Head's field, unchooses Head and saves with another place chosen | no text is saved for Head |
| BF-036 | Text is saved | user chooses Head, types "  Tight and a bit numb " in its field and saves | the Body feelings is saved with the text "Tight and a bit numb" for Head |
| BF-037 | Each place keeps its own text | user types different text for Head and for Chest | each place shows and saves only its own text |
| BF-038 | Spaces only | user types only spaces in a place's field and saves | the text for that place is saved as empty |
| BF-039 | Spoken label | a screen reader reaches a place's text field | it reads the field's label, for example "Head feels" |

### Requirement: Strength is optional
Below the places the form SHALL ask "How strong is it?" with three boxes side by side: Mild, Medium and Strong, with none chosen at first and the choice optional.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-016 | Strength boxes | a place is chosen | the question and three boxes Mild, Medium and Strong are shown with none chosen |
| BF-017 | Strength optional | user saves with a place chosen and no strength | the Body feelings is saved with no strength |

### Requirement: Nothing is required to save
Body feelings SHALL be saved whatever is filled in, including an empty form. No place, no place text and no strength is required.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-021 | A place is enough | user saves with only a place chosen | the Body feelings is saved |
| BF-040 | Empty form saves | user saves with no place chosen and nothing written | the Body feelings is saved with no places and no strength |
| BF-041 | Strength alone | user saves with a strength chosen and no place | the Body feelings is saved with that strength and no places |

### Requirement: Each thought has one Body feelings, edited in place
A thought SHALL have at most one Body feelings. Saving for a thought that already has one SHALL update it, and opening it again SHALL show its saved places, the text of each, and the strength. No earlier versions SHALL be kept. Deleting a thought SHALL delete its Body feelings.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-023 | First save | user saves a Body feelings for a thought that has none | the thought now has a Body feelings |
| BF-024 | Reopen | user chooses a thought that has a Body feelings | the form opens with its saved places, the text of each, and the strength |
| BF-025 | Save again | user changes the form and saves again | the thought still has one Body feelings, with the new values |
| BF-026 | Leave unsaved | user changes the form and leaves without saving | the saved Body feelings keeps its earlier values |
| BF-027 | Thought deleted | user deletes a thought that has a Body feelings | its Body feelings is deleted too |
| BF-028 | Doneness shown | a thought has a Body feelings | the Body feelings picker shows its doneness as m/n done |

### Requirement: User can delete a thought's Body feelings
The Body feelings form SHALL offer Delete only for a thought that already has a Body feelings. Delete SHALL ask for confirmation before deleting anything, and deleting SHALL remove only that Body feelings, never the thought, its belief ratings or its other exercise records.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| BF-029 | Delete offered | user opens the form for a thought that has a Body feelings | a Delete action is shown |
| BF-030 | Not offered when none | user opens the form for a thought with no Body feelings | no Delete action is shown |
| BF-031 | Asks first | user taps Delete | a confirmation asks before anything is deleted |
| BF-032 | Confirmed | user confirms | the Body feelings is deleted and the form closes |
| BF-033 | Cancelled | user cancels the confirmation | the Body feelings is kept and the form stays as it was |
| BF-034 | Rest untouched | a Body feelings is deleted | the thought, its belief ratings and its other exercise records are still there |
| BF-035 | Start over | user opens the form again for that thought | the form is empty |

# Spec Delta

## MODIFIED Requirements

### Requirement: User can edit a thought
The app SHALL let the user change the situation, the anxious thought and the priority of a saved thought, from the Edit item of its card's menu, under the same rules as capture. The edit form SHALL NOT show or change the belief rating. Priority SHALL be changed in place and keep no history. Its Save button SHALL be as wide as the screen's content, and saving SHALL return to the Thoughts list.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-008 | Edit text | user changes the text and saves | the Thoughts list shows the new text and the thought's belief rating is unchanged |
| TC-009 | Edit leaves a field empty | user clears a field and saves | an error is shown and the old text is kept |
| TC-010 | No rating control | user opens the edit form | no rating slider is shown |
| TC-011 | Leave without saving | user leaves the edit form without saving | the old text is kept |
| TC-018 | Save returns to the list | user saves valid changes | the Thoughts list is shown again |
| TC-019 | Full-width Save | user opens the edit form | the Save button spans the full width of the content |
| TC-041 | Edit shows priority | user opens the edit form of a thought with priority Low | the three boxes are shown with Low chosen |
| TC-042 | Edit changes priority | user chooses High on the edit form and saves | the Thoughts list shows the thought with priority High and the same text, and its belief rating is unchanged |
| TC-043 | Older thought needs a choice | user opens the edit form of a thought saved before priority existed and saves without choosing | no box is chosen at first, an error is shown on the priority and nothing is changed |
| TC-044 | No priority history | user changes a thought's priority twice | only the latest priority is kept |
| TC-045 | Rating history untouched | user changes a thought's priority | its belief rating history is the same as before |

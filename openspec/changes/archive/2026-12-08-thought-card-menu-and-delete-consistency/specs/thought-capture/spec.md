# Spec Delta

## MODIFIED Requirements

### Requirement: User can edit a thought
The app SHALL let the user change the situation and the anxious thought of a saved thought, from the Edit item of its card's menu, under the same rules as capture. The edit form SHALL NOT show or change the belief rating. Its Save button SHALL be as wide as the screen's content, and saving SHALL return to the Thoughts list.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-008 | Edit text | user changes the text and saves | the Thoughts list shows the new text and the same rating |
| TC-009 | Edit leaves a field empty | user clears a field and saves | an error is shown and the old text is kept |
| TC-010 | No rating control | user opens the edit form | no rating slider is shown |
| TC-011 | Leave without saving | user leaves the edit form without saving | the old text is kept |
| TC-018 | Save returns to the list | user saves valid changes | the Thoughts list is shown again |
| TC-019 | Full-width Save | user opens the edit form | the Save button spans the full width of the content |

### Requirement: User can delete a thought
The app SHALL ask for confirmation before deleting a thought, whether the delete is started from the Delete item of its card's menu or from the trash icon at the top right of the edit form. A confirmed delete SHALL permanently remove the thought and all of its belief ratings.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TC-012 | Delete confirmed | user chooses Delete from the card menu and confirms | the thought is gone from the Thoughts list |
| TC-013 | Delete cancelled | user chooses Delete from the card menu and cancels | the thought is still there |
| TC-014 | Nothing left behind | a thought is deleted | none of its text or ratings remains stored |
| TC-020 | Trash on the edit form | user opens the edit form | a trash icon is shown at the top right of its app bar |
| TC-021 | Delete from the edit form | user taps the trash icon and confirms | the thought is deleted and the Thoughts list is shown without it |
| TC-022 | Cancel from the edit form | user taps the trash icon and cancels | the thought is kept and the edit form stays as it was, including what was typed |

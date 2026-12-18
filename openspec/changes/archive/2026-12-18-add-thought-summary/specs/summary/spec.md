# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: Month navigation scopes the entire Mood summary`
- TO: `### Requirement: Month navigation scopes the selected summary`

## MODIFIED Requirements

### Requirement: Summary screen shows a summary type selector defaulting to Mood
The Summary screen SHALL show a summary type selector with Mood and Thoughts, Mood selected by default, and SHALL show the content of the selected type below the shared Month chooser. The selected type and the chosen thought SHALL be kept while the user stays in the app.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-001 | Opens on Mood | user opens Summary | Mood is shown as the selected summary type and the Mood summary content is displayed |
| SU-002 | Selector is visible | user is on Summary | the summary type selector with Mood and Thoughts is visible near the top of the screen with Mood active |
| SU-051 | Switch to Thoughts | user taps Thoughts | Thoughts becomes the selected type and the Thoughts summary is shown instead of the Mood summary |
| SU-052 | Switch back to Mood | user is on Thoughts and taps Mood | the Mood summary is shown again |
| SU-053 | Selection kept | user chooses a thought, switches to Mood, goes to another area and returns to Summary | the thought and type are as the user left them |

### Requirement: Month navigation scopes the selected summary
The Summary screen SHALL show a top Month chooser (Previous month, formatted month and year label, Next month) defaulting to the current month, with Next month disabled on the current month. Changing the month SHALL reload the selected summary, and the chosen month SHALL stay the same when the user switches between Mood and Thoughts.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| SU-038 | Defaults to current month | user opens Summary | the top chooser shows the current month and year and Next month is disabled |
| SU-039 | Step to previous month | user taps Previous month | the month shifts back one month, the selected summary reloads for that month, and Next month becomes enabled |
| SU-040 | Return to current month | user is on the previous month and taps Next month | the month returns to the current month and Next month becomes disabled |
| SU-042 | Touch targets on month controls | the month navigation bar is shown | Previous month and Next month buttons are each at least 48 high |
| SU-054 | Month kept across types | user steps to November on Mood and taps Thoughts | the Thoughts summary is shown for November |

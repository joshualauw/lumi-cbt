# Spec Delta

## RENAMED Requirements

- FROM: `### Requirement: App opens on Thoughts`
- TO: `### Requirement: App opens on Diary`

## MODIFIED Requirements

### Requirement: App opens on Diary
The app SHALL open on the Diary area every time it starts. The bottom bar's items and their order SHALL not change.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| AN-005 | Fresh start | the app starts | the Diary area is shown and Diary is marked selected |
| AN-006 | Restart after leaving on Exercises | user closes the app while on Exercises and opens it again | the Diary area is shown |
| AN-014 | Other areas one tap away | the app starts and user taps Thoughts | the Thoughts area is shown and Thoughts is marked selected |
| AN-015 | Bar order unchanged | the app starts | the bottom bar still lists Thoughts, Exercises, Diary, Supplements and Settings, in that order |

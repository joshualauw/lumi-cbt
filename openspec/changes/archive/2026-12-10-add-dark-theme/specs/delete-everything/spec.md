# Spec Delta

## ADDED Requirements

### Requirement: Delete everything keeps the theme choice
Delete everything SHALL NOT change the theme choice. It is a preference of this phone, not the user's data.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DV-014 | Theme kept | the theme choice is Dark and the user taps Delete in the Delete everything dialog | Everything deleted is shown, the app is still dark and the Theme tile still reads Dark |

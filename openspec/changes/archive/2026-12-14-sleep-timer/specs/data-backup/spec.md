# Spec Delta

## MODIFIED Requirements

### Requirement: A backup made before daily basics still imports
The daily basics list SHALL be optional when reading a backup. A backup without it SHALL import normally and leave daily basics empty. Missing optional fields (sleep, sleepStart, sleepEnd, movement, eating, or notes) on a daily basics item SHALL default to unset or empty.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-059 | Older backup | a backup made before daily basics is imported | it imports and every day's Daily basics card says Nothing logged for this day. |
| DB-060 | Optional fields omitted | a daily basics item omits sleepStart, sleepEnd, movement, eating, and note fields | it imports with those fields unset or empty |

### Requirement: Daily basics in a backup are checked
Before anything changes, the app SHALL check each daily basics item: it needs an id, a valid `YYYY-MM-DD` day, and timestamps; ids and days SHALL be unique; sleep (when present) SHALL be greater than 0 and at most 24 hours; optional `sleepStart` and `sleepEnd` (when present) SHALL be integers with `sleepEnd > sleepStart`; movement (when present) SHALL be one of none, light, active; eating (when present) SHALL be one of bad, okay, good. Invalid files SHALL show "This backup file is damaged" and change nothing. Unknown fields SHALL be ignored.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| DB-061 | Invalid sleep | a daily basics item has sleep 0, -1, or 25 | This backup file is damaged is shown and nothing changes |
| DB-077 | Non-half-hour sleep and sleep times round trip | a daily basics item has sleep 7.33 with sleepStart and sleepEnd timestamps | it exports and imports cleanly with exact sleepHours, sleepStart, and sleepEnd preserved |
| DB-062 | Invalid movement or eating | a daily basics item has movement intense or eating great | This backup file is damaged is shown and nothing changes |
| DB-063 | Impossible or duplicate day | a daily basics item has day 2026-02-30 or two items share 2026-12-08 | This backup file is damaged is shown and nothing changes |
| DB-064 | Missing or mistyped field | a daily basics item has no id or a sleep value written as text | This backup file is damaged is shown and nothing changes |
| DB-065 | Unknown field ignored | a daily basics item has an extra unknown field | it imports and loads the same daily basics item as without the field |

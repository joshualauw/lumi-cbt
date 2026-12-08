# Spec Delta

## ADDED Requirements

### Requirement: Card shows the thought's priority as a flag
A thought card SHALL show a small flag icon directly below its ellipsis button, in a soft, muted color: red for High, yellow for Medium and blue for Low. All three SHALL use the same flag shape and differ only in color. A thought with no priority SHALL show no flag. The flag SHALL be decorative, not a button, and a screen reader SHALL read the card with "Priority high", "Priority medium" or "Priority low".

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-035 | High flag | a thought has priority High | its card shows a soft red flag |
| TL-036 | Medium flag | a thought has priority Medium | its card shows a soft yellow flag |
| TL-037 | Low flag | a thought has priority Low | its card shows a soft blue flag |
| TL-038 | No priority, no flag | a thought has no priority | its card shows no flag |
| TL-039 | Below the menu button | a thought has a priority | the flag is shown below the ellipsis button and the button is still at least 48dp wide and tall |
| TL-040 | Same shape | thoughts have priority High, Medium and Low | their flags have the same shape and differ only in color |
| TL-041 | Spoken label | a thought has priority High | the card's spoken label includes "Priority high" |
| TL-042 | Flag is not a button | user taps a card's flag | that thought's detail page opens, as for any tap on the card but its ellipsis button |

### Requirement: List order ignores priority
The Thoughts area SHALL keep listing thoughts newest first by when they happened, whatever their priority. It SHALL NOT offer sorting or filtering by priority.

#### Scenarios

| Code | Scenario | WHEN | THEN |
|---|---|---|---|
| TL-043 | Order unchanged | a thought with priority Low happened later than one with priority High | the Low thought is listed above the High one |
| TL-044 | No priority controls | user opens the Thoughts area | no sort or filter by priority is offered |

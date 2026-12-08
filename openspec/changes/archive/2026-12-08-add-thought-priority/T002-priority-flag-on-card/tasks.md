# Tasks

## 1. The flag

- [x] 1.1 [feat] Add three muted flag color tokens to `lib/theme/` and a theme test that each has at least 3:1 contrast against the card surface; verify the test passes
- [x] 1.2 [feat] Build `PriorityFlag`: one flag icon, colored by level, excluded from semantics and not tappable; verify in a widget test
- [x] 1.3 [test] Cover the flag widget: red, yellow and blue by level, same icon for all three (covers TL-035, TL-036, TL-037, TL-040)

## 2. On the card

- [x] 2.1 [feat] Show `PriorityFlag` in `ThoughtRow` below the ellipsis button, only when the thought has a priority, and add "Priority high/medium/low" to the card's spoken label; verify the card shows the flag under the menu button
- [x] 2.2 [test] Card tests: flag per level, no flag without a priority, flag below the button with the button still 48dp, spoken label includes the priority, tapping the flag opens the detail (covers TL-038, TL-039, TL-041, TL-042)
- [x] 2.3 [test] Order and detail tests: a later Low thought is listed above an earlier High one, no sort or filter control for priority exists, and the detail of a High thought shows nothing about priority (covers TL-043, TL-044, TD-015)

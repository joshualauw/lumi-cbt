# Tasks

## 1. Order

- [x] 1.1 [feat] In `lib/db/daos/thoughts_dao.dart` change `watchThoughts` to order by `t.created_at DESC, t.id DESC`; verify `flutter analyze` is clean
- [x] 1.2 [test] Update `test/db/thoughts_dao_test.dart`: thoughts come newest saved first whatever their happened-at, a priority does not change the order, and two thoughts saved in the same millisecond keep a stable order by id; remove the tests that expected a backdated thought lower in the list; verify the tests pass (covers TL-002, TL-043)

## 2. Display

- [x] 2.1 [feat] In `thought_row.dart` show `thought.createdAt` and pin the date to the card's right edge on its bottom line with `Positioned(right: Spacing.lg, bottom: Spacing.lg)`, keeping a one-line gap in the text column, matching the mockup frame "Thoughts list"; verify `flutter analyze` is clean
- [x] 2.2 [feat] In `thought_quote_card.dart` show `thought.createdAt`, matching the mockup frame "Thought detail"; verify `flutter analyze` is clean
- [x] 2.3 [test] Update the list, card and detail widget tests under `test/features/thoughts/`: a row shows the saved date and time in `DD/MM/YYYY HH:mm`, the date sits against the card's right edge and below the rating line, newest saved is listed first, a Low priority thought saved later is above a High one, and the detail's grey card shows the saved date; remove the backdated and "save time not shown" tests; verify the tests pass (covers TL-001, TL-002, TL-043, TL-045, TL-046, TD-001)
- [x] 2.4 [test] Update the picker tests under `test/features/exercises/` (`picker_order_test.dart`, `exercise_pick_test.dart`): newest saved first inside each group, fully done below, and drop the scenario where a later-saved thought happened earlier; verify the tests pass (covers ET-004, ET-005, ET-006, ET-007, ET-022)
- [x] 2.5 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all three tickets are done; GLOSSARY.md is updated at archive through `/domain-expert`, never by a task.

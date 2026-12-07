# Tasks

Nothing is committed unless the user asks. Widget tests follow the project rules (real in-memory database through `tester.runAsync`, fixed fake time, unmount then pump before closing); start from `test/helpers/thoughts_test_app.dart`. TC-014 (nothing left behind) is data-level and already covered by `test/db/thoughts_dao_test.dart`; it does not change. The menu's popup is opened by tapping its button, then the item by its label.

## 1. Edit page

- [x] 1.1 [feat] In `ThoughtForm.edit` replace the Cancel text button with `DeleteIconButton` in the app-bar actions, add an `onDelete` callback and drop `onCancel` from the edit constructor (the create form keeps its Cancel); verify `flutter analyze` passes
- [x] 1.2 [feat] In `EditThoughtScreen` make Save return to the list with `popOrGo(context, '/thoughts')` and make the trash run `confirmDelete` (title "Delete this thought?", message "Its ratings and exercise records are deleted too. This cannot be undone.") then `deleteThought`, with the screen closing through its existing missing-thought listener; verify `flutter analyze` passes
- [x] 1.3 [test] Update `thought_form_test.dart` and `edit_thought_test.dart`: no rating slider, Save spans the full content width, saving shows the Thoughts list with the new text and the same rating, a cleared field shows its error and keeps the old text, the back arrow leaves with the old text kept, the trash icon is at the top right, confirming deletes the thought and shows the list without it, cancelling keeps the thought and what was typed; verify tests pass (covers TC-008, TC-009, TC-010, TC-011, TC-018, TC-019, TC-020, TC-021, TC-022)

## 2. Thought card

- [x] 2.1 [feat] Rewrite `ThoughtRow`: situation and thought without `maxLines` or overflow, the rating as plain text in the anxious thought's text size with no icon (delete `thoughtRatingIcon`), the `InkWell` kept for the ripple only (empty `onTap`, `excludeFromSemantics: true`), a text-column `Semantics` label that leaves the menu reachable, and a `PopupMenuButton` (ellipsis, 20 icon, tooltip "Thought actions", 48dp target) with Edit (pencil), Rescore and Delete (shared `deleteIcon`) calling `onEdit`, `onRescore` and `onDelete`; verify `flutter analyze` passes
- [x] 2.2 [feat] In `ThoughtsScreen` stop opening the detail on tap and wire the row: `onEdit` pushes `/thoughts/${id}/edit`, `onRescore` does nothing, `onDelete` runs the same `confirmDelete` wording as the edit page then `deleteThought`, checking `mounted` after the dialog; verify `flutter analyze` passes and the list shows the new cards
- [x] 2.3 [test] Update `thoughts_list_test.dart`: the row shows situation, thought, rating and date with no rating icon, a long situation and thought are both shown in full (replaces the two-line test), the rating text has the same size as the anxious thought, order and latest rating still hold, and the "detail also shows the situation" test is removed; verify tests pass (covers TL-001, TL-002, TL-004, TL-012, TL-013, TL-014)
- [x] 2.4 [test] Add `test/features/thoughts/screens/thought_card_menu_test.dart`: tapping a card opens nothing, every card has an ellipsis button of at least 48dp, the menu lists Edit with a pencil, Rescore and Delete with the trash icon in that order, Edit opens the edit form with that thought's text, Rescore closes the menu and changes nothing, Delete shows the confirmation with the thought still listed, confirming removes it, cancelling keeps it, the menu's confirmation is identical to the edit page's, and the capture form shows no trash icon; verify tests pass (covers TL-015, TL-016, TL-017, TL-018, TL-019, TL-020, TL-021, TC-012, TC-013, DA-002, DA-003, DA-007)

## 3. Remove the detail screen

- [x] 3.1 [refactor] Search for every use of `ThoughtDetailScreen`, `/thoughts/$id` pushes and `thoughtRatingIcon`, then delete `thought_detail_screen.dart`, its route and import in `router.dart`, and `test/features/thoughts/screens/thought_detail_test.dart`; verify `flutter analyze` passes and the search finds no leftovers
- [x] 3.2 [test] Run the whole suite and the analyzer; fix anything the removals broke; verify `flutter test` and `flutter analyze` pass (covers TL-005, TL-006, TL-007, TL-008, TC-001, TC-002, TC-003, TC-005, TC-006, TC-007, TC-016, TC-017 still holding)

## Workflow follow-up

- At archive, edit the `thought-list` main spec's Purpose directly: it still says users can "open any thought".
- The Detective bottom sheet is untouched on purpose; it changes when the Rescore screen is planned.

# Proposal

## Why

The app now has two different ways to delete: a big outlined "Delete" button on the thought detail, and a trash icon in the Detective form's app bar. Opening a thought also takes two screens (detail, then edit) for what is one job. This change makes deleting look and work the same everywhere, and turns the thought card into the one place that offers a thought's actions, so every later action (Rescore, and whatever follows) has a home.

## What Changes

- Every delete is a trash icon at the top right of the screen's app bar, followed by a confirmation. A card's menu uses the same trash icon on its Delete item. The rule is written once and shared by the thought and Detective deletes.
- Thought cards are no longer buttons: tapping one gives only the touch ripple and opens nothing.
- Each card shows the full situation and anxious thought, with no cut-off. The situation stays quieter and smaller than the thought.
- The belief rating on a card loses its icon and uses the same text size as the anxious thought.
- Each card has a small ellipsis button (still a 48dp touch target) opening a menu: Edit (pencil icon), Rescore, Delete (trash icon), in that order. Rescore only closes the menu for now.
- Edit opens the edit page: no rating slider, a full-width Save button, and the trash icon at the top right. Saving returns to the Thoughts list.
- **BREAKING (screens):** the thought detail screen is removed, with its route and tests. Nothing opens it any more.

## Capabilities

### New Capabilities
- `delete-actions`: how deleting looks and behaves everywhere in the app: the trash icon, where it sits, and the confirmation that always comes first.

### Modified Capabilities
- `thought-list`: the card shows its text in full and the rating without an icon; the "open a thought" requirement is replaced by cards that are not buttons and a card menu.
- `thought-capture`: editing is reached from the card menu, Save is full width and returns to the list; deleting works from the card menu and from the edit page's trash icon.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | shared-delete-action | — | One shared trash icon button and one confirmation, used by the Detective form in place of its own |
| T002 | thought-card-menu | T001 | Thought card without a tap action, full text and new rating look, ellipsis menu, edit page with trash and Save back to the list, and the detail screen removed |

## Impact

- **Users and features** (from `GLOSSARY.md`): Me; Thought capture; Exercises (the Detective form's delete); Rescore (only its menu item, which does nothing yet).
- **Code**: `lib/shared/` (new delete helper), `lib/features/thoughts/` (card, list screen, form, edit screen; detail screen removed), `lib/features/exercises/screens/detective_form_screen.dart`, `lib/app/router.dart`, and the matching tests under `test/`.
- **Dependencies**: none new.
- **Specs**: the Purpose line of `thought-list` still says users can "open any thought"; it is a main-spec line that a delta cannot change, so it is edited at archive.
- **GLOSSARY.md**: no update needed. No new term; Rescore keeps its meaning.
- **ARCHITECTURE.md**: no update needed. The delete helper is used by two features, which is what `shared/` is for.

### Out of scope

- The destination of the Detective bottom sheet: it stays as it is until the Rescore screen exists.
- The Rescore screen itself and what Rescore does.
- The capture form's wording, and its Cancel button.
- Any other new delete (there is none yet); this only fixes the rule.
- Showing a thought's exercise records on its card.

### Assumptions

- Save was already full width on the edit form; this change keeps it that way and writes it down.
- The edit page shows the trash icon where Cancel was, so its top right holds one action. Leaving without saving is the back arrow (TC-011 still holds). The capture form keeps its Cancel button.
- Rescore's menu icon is the psychology icon the card used for the rating, since it is going away from the card.
- The rating text keeps its primary color; only the icon and the size change.
- The thought delete confirmation now also says its exercise records are deleted, since they go with the thought (DE-016).
- The edit route stays `/thoughts/:id/edit`; only the `/thoughts/:id` detail route goes.

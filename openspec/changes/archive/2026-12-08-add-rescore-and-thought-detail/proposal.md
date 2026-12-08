# Proposal

## Why

Rescore is the point of the homework: after working a thought through an exercise, the user records how strongly they believe it now. The menu item exists but does nothing, the Detective sheet only says "Go to Thoughts", and the rating history the app already stores is never shown. This change lets the user rescore from wherever they are, see the old rating while choosing the new one, and look back at how a thought's rating changed.

## What Changes

- **Rescore dialog.** A dialog with one slider, Cancel and Save. It shows the anxious thought, starts at the latest rating, marks that old rating with a dot on the slider track and a "Last rating: N" line, and keeps Save disabled until the value differs. Saving adds a new belief rating; earlier ratings stay as history.
- **Three ways in.** The card menu's Rescore item (saving stays on the list), the Rescore button on a thought's detail page (saving stays on the detail), and the Detective sheet (saving opens the thought's detail).
- **Thought detail page is back.** Tapping a card opens it. It shows the thought in a grey card (situation, anxious thought, when it happened) and a "Belief ratings" list, newest first, each card with the value (no "/10") and when it was given. Its app bar has Edit (pencil) left of Delete (trash), both behaving exactly like the card menu's.
- **Detective sheet.** "Go to Thoughts" becomes a prominent "Rescore now" and a "Not now" text button. Not now, swiping, tapping outside and Back still go to the Thoughts list; "Rescore now" closes the sheet, then opens the dialog. Cancelling the dialog goes to the list.
- **Card rating chain.** The card's rating shows the first rating and the latest, "8 → 4", without "/10" (one rating shows just its value). With three or more ratings a small Expand button shows the whole chain, oldest first ("8 → 6 → 10 → 4"), and turns into Collapse.
- **Shared pieces.** The slider's old-value marker, the rescore dialog, the grey thought card (also used by the Detective form, which gains the date line), the rating history card, one edit icon next to the shared delete icon, and one confirm-then-delete helper for thoughts.

## Capabilities

### New Capabilities
- `rescore`: setting a new belief rating on a thought through the rescore dialog: what it shows, when it can save, and that every rating is kept as history.
- `thought-detail`: the thought detail page: what it shows, its rating history, and its edit, delete and rescore actions.

### Modified Capabilities
- `thought-list`: tapping a card opens its detail instead of doing nothing; the card menu's Rescore opens the rescore dialog; the card shows how the rating changed, from first to latest, with an Expand and Collapse chain.
- `detective-exercise`: the sheet after saving offers "Rescore now" and "Not now" instead of one button to Thoughts.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | rating-history-data | — | Add a rating and read a thought's rating history, newest first; no migration |
| T002 | rescore-dialog | T001 | Old-value marker on the shared slider, the shared rescore dialog, and the card menu's Rescore opening it |
| T003 | thought-detail | T002 | Detail page opened by tapping a card, shared grey thought card and history card, edit and delete actions, the Rescore button, shared edit icon and delete helper |
| T004 | detective-sheet-rescore | T002, T003 | "Rescore now" and "Not now" on the Detective sheet, and where each path lands |
| T005 | card-rating-chain | T001 | The card's first-to-latest rating, the Expand and Collapse chain, and the first rating and rating count in the list query |

## Impact

- **Users and features** (from `GLOSSARY.md`): Me; Rescore (now working); Thought capture (the detail page); Exercises (the Detective sheet).
- **Code**: `lib/db/daos/thoughts_dao.dart`, `lib/features/thoughts/` (providers, rating picker, rescore dialog, thought card and history card, detail screen, list screen and card, edit screen's delete), `lib/features/exercises/screens/detective_form_screen.dart`, `lib/shared/` (edit icon), `lib/app/router.dart`, and the matching tests under `test/`.
- **Dependencies**: none new. No database migration: `belief_ratings` already keeps one row per rating. The list query gains the first rating and the rating count as subqueries.
- **GLOSSARY.md**: a small update through `/domain-expert` at archive. The Open question "Should Rescore keep history of all ratings (assumed yes)?" is answered yes and leaves Open; the Rescore row may note that the history is shown on the thought. Not edited here.
- **ARCHITECTURE.md**: no update needed.
- **Specs not changed**: `delete-actions` already requires the trash icon at the top right with a confirmation; the detail page follows it. `thought-capture` is unchanged: capture has no earlier rating, so its slider has no marker.

### Out of scope

- A note or reason with a rating.
- Charts of the history.
- Editing or deleting a single rating.
- Change arrows, labels or "first rating" markers on history cards.

### Assumptions

- Saving a rescore from the card menu stays on the Thoughts list; the card shows the new rating by itself.
- After a rescore saved from the Detective sheet, Back from the detail page goes to the Thoughts list.
- The dialog shows a "Rescore" title, the anxious thought and "How strongly do you believe it now?".
- A rating's time is the real moment it was given, not when the thought happened.
- The Rescore button sits on the same row as the "Belief ratings" title, right-aligned.
- The card uses the "→" arrow and drops "/10", like the history cards.
- The Expand button appears only with three or more ratings, since two ratings already show the whole change.
- Which cards are expanded is not remembered after leaving the Thoughts list.
- Comments follow `AGENTS.md`: under 50 words, only where the logic is complex.

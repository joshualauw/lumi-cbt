# Proposal

## Why

The thought detail's Exposures section is one tall card of stacked rows, capped at 300 high and scrolling inside itself. It works, but the user prefers a swipeable, one-exposure-at-a-time design, which also keeps the section a steady height while the Exercises below stay put. This is a design preference, not a fix for a problem.

## What Changes

- **A pager instead of a list.** The Exposures section shows one exposure per page as a card with the same content as today's row: its date, its score pill, a chevron and its note in full. The user swipes between exposures.
- **A timeline.** The oldest exposure is at the far left and the newest at the far right, and the section opens on the newest. Swiping right (new content appears from the left) goes to older exposures, and swiping left comes back to newer ones. **Changed behavior:** the "newest first" list order of EH-004 becomes this left-to-right order.
- **Windowed dots below the pager.** One dot per exposure, the current one larger and in the primary colour. At most 7 dots show at a time; the window slides with the current page, and a dot at a window edge that has more pages beyond is drawn smaller. Tapping a visible dot jumps straight to that exposure. With 7 or fewer exposures every dot shows at normal size, and with one exposure there are no dots.
- **A steady height.** Every page takes the height of the tallest card, so the Exercises below never move while swiping. The 300 cap and the inner scroll go away.
- **Unchanged:** the title with the count, the empty message, tapping a card to open that day in the Diary, and the rule that the section never edits or deletes. The Diary, how exposures are made, the belief rating card and the Exercises section are not touched.

### Decision for the user to confirm

- **No "n / total" counter** next to the dots. The title already shows the total, and the dots show the position. Easy to add later.

## Capabilities

### Modified Capabilities

- `exposure-history`: the section is a pager of cards laid out oldest to newest and opening on the newest, with windowed dots that jump to a page, one steady height, and the touch and spoken rules for cards and dots.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | exposure-dots | — | The pure rule that picks which of up to many dots show and which are small, and the dots widget with its tap targets |
| T002 | exposure-pager | T001 | Replace the section's list with the pager of cards, opening on the newest, with the steady height, the dots below, the spoken labels, and the old cap removed |

## Impact

- **Users and features** (GLOSSARY.md): Me; Exposures, on the thought detail only.
- **Out of scope**: any change to the Diary or to how exposures are created, edited or deleted, the belief rating card, the Exercises section, a "n / total" counter, peeking at the next card, dots for anything but this section, and a way to jump to an exposure beyond the visible dots other than swiping.
- **Code**: `lib/features/exposures/widgets/thought_exposures_section.dart` (the list becomes the pager; `thoughtExposuresMaxHeight` is removed), a new dots widget and a small window-rule file in `lib/features/exposures/`, and the section's tests in `test/features/exposures/`. No database, provider or backup change: the pager reads the same stream and reverses it for display.
- **Data**: none.
- **GLOSSARY.md**: no change. No new term; the Exposure term does not describe how it is shown.
- **ARCHITECTURE.md**: probably no change. The dots are a small custom widget in the exposures feature, because Flutter has no page-dots widget and the stack takes no third-party UI package. One deviation is recorded in T001's design: the dot tap targets are 48 high but 40 wide, because seven 48-wide targets (336) do not fit a 360-wide phone with 16 gutters. Whether to write that into the Accessibility row is decided at archive, with the user.
- **UI**: yes, so `mockup.html` is expected. It covers the section with 3 exposures on the newest, a middle and the oldest page, 8 exposures on the newest page, 12 exposures on a middle and the oldest page, one exposure, a long note, and the empty state, with arrows for swiping right to older.

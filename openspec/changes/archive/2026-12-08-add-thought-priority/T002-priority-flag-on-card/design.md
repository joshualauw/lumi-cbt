---
status: done
depends_on: [T001]
---

# Design

## Context

See proposal.md for why. `ThoughtRow` (`lib/features/thoughts/widgets/thought_row.dart`) is a `Card` with the text in a padded column and the ellipsis `PopupMenuButton` in a `Positioned(top: Spacing.xs, right: 0)` inside a 48dp right gutter (`_menuWidth`). The row's `Semantics` label is one string built from the situation, anxious thought, rating and date; the whole card is tapped to open the detail. T001 adds `ThoughtSummary.priority` (nullable).

## Goals / Non-Goals

**Goals:**
- A quiet colored flag under the menu button, and a spoken "Priority ..." label.

**Non-Goals:**
- Priority on the detail screen, in the exercise dropdown, or in the list order.
- A tappable flag.

## Decisions

- **Placement**: a second `Positioned` in the same gutter, below the 48dp menu button (top about 48dp plus a small gap), right-aligned with it. The text column already reserves `_menuWidth` on the right, so no text reflow. Alternative: a flag in the text column next to the date; rejected because the user asked for it below the ellipsis and it would crowd the rating line.
- **Widget**: `PriorityFlag(priority)` in `features/thoughts/widgets/`, an `Icon(Icons.flag)` of one shape for all levels, size about 20, wrapped in `ExcludeSemantics` because the card's label carries the meaning. It is not wrapped in anything tappable, so a tap falls through to the card's `InkWell` (TL-042).
- **Colors**: three muted tokens in `lib/theme/` (for example a brick red, a mustard and a dusty blue), defined next to the other theme tokens, each at least 3:1 against the card surface so the flag stays visible without alarming. They are provisional, like the green seed (ARCHITECTURE.md Open lists the palette as open); no change to that file. The picker's green (T001) stays separate.
- **Spoken label**: when the priority is set, append "Priority high." (or medium or low) to the existing `Semantics` label in `ThoughtRow`, after the rating. No flag and no words when it is null.
- **Detail and order untouched**: nothing in `thought_detail_screen.dart`, `ThoughtQuoteCard` or `watchThoughts()` changes; tests lock this in (TD-015, TL-043, TL-044).

## Risks / Trade-offs

- [Muted yellow looks faint on the light card] → check the 3:1 contrast in a theme test and pick a deeper mustard rather than a bright yellow.
- [Flag overlaps the menu button's touch area] → keep it outside the button's 48dp box and assert the button size in a test (TL-039).
- [Color is the only difference between levels] → accepted by the user (plain shape cue); the spoken label and the picker's text cover non-visual use.

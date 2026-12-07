---
status: done
depends_on: []
---

# Design

## Context

`ThoughtRow` currently shows the anxious thought (`bodyLarge`, two lines), the rating line tight under it, a small gap, then the date and time, because the previous change removed the situation. The `thought-list` delta in this change brings the situation back above the thought, quieter and smaller than it (TL-001, TL-012), and retires TL-011. The detail is unchanged. See `proposal.md`.

## Goals / Non-Goals

**Goals:**
- The row reads top to bottom: situation (muted, one line), anxious thought (two lines at most, slightly larger), rating line (tight under the thought), a small gap, date and time.
- The thought stays the visual lead; the situation is context.

**Non-Goals:**
- No change to the rating line, the date format, tapping, ordering or the New thought button.
- No change to the detail screen.

## Decisions

- **Situation:** a `Text` in `bodyMedium` with the theme's muted color `colorScheme.onSurfaceVariant` (the same color the date uses), `maxLines: 1` with an ellipsis (the original card showed it on one line), placed first in the card's `Column`.
- **Thought a little larger:** it stays `bodyLarge` (16 against the situation's 14). Alternatives: the situation in `bodySmall` (12), rejected because 16 against 12 is more than "a little"; the thought in `titleMedium`, rejected because it would change the card's whole feel for a small gain.
- **Spacing:** a very small space (`Spacing.xs`) between the situation and the thought, so they read as one group; the rating stays tight under the thought and the small gap stays before the date, as before.
- **Semantics:** the single combined label becomes "{situation}. {thought}. Belief rating {N} out of 10. {date and time}."
- **Contrast:** `onSurfaceVariant` on the card surface is a Material 3 pairing that meets the 4.5:1 text contrast `ARCHITECTURE.md` asks for, as the date already relies on.
- **Tests** in `thoughts_list_test.dart`:
  - a row shows the situation, anxious thought, rating, and date and time (TL-001);
  - the situation is above the thought, uses `onSurfaceVariant` while the thought does not, and has a smaller font size (TL-012);
  - the old "situation is not on the row" test goes away with TL-011; the order, long text, latest rating and gap tests stay (TL-002, TL-003, TL-004).

## Risks / Trade-offs

- [A long situation makes the card taller] → one line with an ellipsis.
- [The situation could compete with the thought] → muted color, one size smaller, one line.
- [Tests that find the situation text on the list may also find it on a detail pushed over the list] → finders skip offstage widgets, as the existing tests already rely on.

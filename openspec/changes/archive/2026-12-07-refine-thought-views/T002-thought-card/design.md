---
status: done
depends_on: []
---

# Design

## Context

`thought_date.dart` has two formats ("6 Dec" for rows and "6 December 2026" for the detail). `ThoughtRow` shows the anxious thought, the situation, the short date and a circular rating badge. The `thought-list` delta in this change removes the situation from the row, shows date and time, and keeps the rating (scenarios TL-001, TL-003, TL-004, TL-011). The detail screen also formats the date, so it moves to the new format here; its layout changes are in T003. See `proposal.md`.

## Goals / Non-Goals

**Goals:**
- One date-and-time format used by the row and the detail.
- The row reads top to bottom: anxious thought, the rating line tight under it, a small gap, then the date and time.

**Non-Goals:**
- No change to what the DAO returns (it already has `createdAt` in milliseconds).
- No change to row tapping, ordering, or the New thought button.

## Decisions

- **One formatter**, `formatThoughtDate(int timestamp)` in `lib/features/thoughts/logic/thought_date.dart`, returns `DD/MM/YYYY HH:mm`: zero-padded day, month, hour and minute, a four-digit year, 24-hour clock, the device's local time. It replaces `formatShortDate` and `formatFullDate`, and both call sites (row, detail) switch to it. Alternative: the `intl` package; rejected again to keep dependencies down, the format is fixed and short.
- **Row layout** in `thought_row.dart`, a single `Column` replacing the old row with a circle:
  1. the anxious thought, `maxLines: 2`, ellipsis (TL-003);
  2. a very small space (`Spacing.xs`), then the rating line: a leading icon (`Icons.psychology_outlined`, small) and the text "Belief rating: X/10" in the term the glossary uses;
  3. a small gap (`Spacing.md`), then the date and time in the muted small style.
  The situation line is removed, so the model's `situation` is simply not read here.
- **Tap target and semantics:** the whole card stays one 48dp-or-more tappable tile. Its single semantics label becomes "{thought}. Belief rating {N} out of 10. {date and time}." The situation is no longer announced on the row.
- **Tests:**
  - `thought_date_test.dart` is rewritten for the one format (zero padding, the year boundary, midnight and 23:59).
  - `thoughts_list_test.dart` updates its finders: the date is "DD/MM/YYYY HH:mm", the rating text is "Belief rating: N/10", the situation is absent (TL-011), and a spacing check asserts the gap between rating and date is larger than the gap between thought and rating.
  - `thought_detail_test.dart` updates only the date expectation here.
- **Spec:** the delta in `specs/thought-list/spec.md` is applied at archive; this ticket does not edit main specs.

## Risks / Trade-offs

- [The icon may read as decoration or as the wrong metaphor] → one `IconData` constant; swap after seeing it on the device.
- [DD/MM vs MM/DD confusion] → the user chose `DD/MM/YYYY`; the format is covered by a test with a day above 12.
- [Local time zone makes tests flaky] → tests build their timestamps from local `DateTime` values, as the existing date tests do.
- [A row with only text and a score line may feel sparse] → judged on the device; layout spacing constants are the only knobs.

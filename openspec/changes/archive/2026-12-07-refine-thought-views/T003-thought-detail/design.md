---
status: done
depends_on: [T002]
---

# Design

## Context

`ThoughtDetailScreen` shows four labelled values and puts Edit and Delete side by side in a `Row`. Labels use `labelMedium`, values `bodyLarge`, and the buttons use the default button text. T002 moves the date to the new format. This ticket changes the layout and enlarges the detail's labels and values. The whole-app text bump that T001 tried was dropped, so sizes here are relative to Material's default theme. After a first version with full-width buttons, the user asked for smaller, not-full-width buttons. See `proposal.md`, and the `thought-list` delta for TL-009 and TL-010.

## Goals / Non-Goals

**Goals:**
- Edit above Delete, stacked and centered, both the same width and clearly narrower than the screen, with clear space between the details and the buttons and between the two buttons.
- Detail labels and values visibly larger than before; the buttons' text stays at the default size.

**Non-Goals:**
- No change to what Edit and Delete do, or to the delete confirmation dialog.
- No change to the capture and edit forms.

## Decisions

- **Stacked, centered, smaller buttons:** replace the `Row` with a `Column`: the Edit `FilledButton` first, then the Delete `OutlinedButton` (error colored). The pair is centered, and both buttons get the same width: the longer label ("Delete") plus the button's own padding, and at least half the content width (50%, set with a `LayoutBuilder`), and 48 high (the smallest height that meets the 48dp touch target in `ARCHITECTURE.md`). Alternatives: left-aligned under the details, rejected by the user in favor of centered; fixed pixel width, rejected, it ignores the device font setting; full width, the first version, rejected.
- **Spacing:** a large gap (`Spacing.xxl`) between the last detail and Edit, and a medium gap (`Spacing.lg`) between Edit and Delete, so the destructive button is not an accidental neighbor.
- **Larger text, relative to the default theme:** labels use `titleSmall` (muted) and values use `titleLarge`, one step up from today's `labelMedium` and `bodyLarge`. The buttons use the default button text, with no style override. Alternative: hard-coded point sizes; rejected, they would ignore the theme and the device font setting.
- **Date:** the "Captured" value uses `formatThoughtDate` from T002.
- **Tests** in `thought_detail_test.dart`:
  - Edit sits above Delete, both have the same width, are narrower than the detail's content width and centered, are 48 high, and the gap above Edit is larger than the gap between two detail items (TL-009);
  - the value style is larger than the body style of the same theme, and the button label size equals the theme's default button label size (TL-009);
  - the existing open, back, delete confirm and cancel tests keep passing (TL-009, TL-010, TC-012, TC-013).

## Risks / Trade-offs

- [Larger values push the buttons off a small screen] → the detail already scrolls (`SingleChildScrollView`); Edit and Delete sit at the end of the scroll.
- [`titleLarge` may be too big for a long anxious thought] → values wrap freely; the style is one line to change after seeing it.
- [A small centered button pair can look lost under left-aligned text] → centered by the user's choice; alignment is one line to change.
- [Style assertions in tests are brittle] → they compare against the same theme's other styles, not numbers.

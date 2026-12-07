# Proposal

## Why

After trying the Flutter port on a phone, the thought views need polish: the list card is crowded (the situation competes with the thought, the rating sits in a big circle that reads as decoration), the detail screen's buttons sit side by side and its text is small, and dates without a time lose information when several thoughts are captured in a day. These are small, user-driven refinements, and one of them (removing the situation from the row) changes what `thought-list` says, so it is its own change and not part of the port.

## What Changes

- **Date and time everywhere a capture date shows:** the row and the detail use one format, `DD/MM/YYYY HH:mm` (24-hour, device-local time, zero-padded), replacing "6 Dec" and "6 December 2026".
- **Thought card (list row):**
  - The situation is removed from the row (it stays in the detail).
  - The belief rating moves out of the big circle into a line under the anxious thought: an icon, then "Belief rating: X/10".
  - Top to bottom: the anxious thought (two lines at most), the rating line directly under it (tight), a small gap, then the date and time.
- **Thought detail:** Edit above Delete, stacked and centered, both buttons the same width and smaller (not full width), with a gap between the details and the buttons and a gap between the two buttons; larger text for the detail's labels and values (the buttons' labels keep the default size).
- The term stays **Belief rating** (not "score"), as in `GLOSSARY.md`.

Assumptions (minor, recorded rather than asked): the rating icon is a Material "psychology" icon (easy to swap); the delete confirmation dialog keeps its default look; the detail's date label stays "Captured"; no existing data changes, since only presentation changes.

**Out of scope:** the capture and edit forms' layout, the Exercises area, dark theme, any change to what is stored, a user setting for text size, a whole-app text size change (tried at +10% on the device and dropped), merging `experiment/flutter` into `dev`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `thought-list`: a row no longer shows the situation, and it shows the capture date and time (not only the date); the detail also shows the capture date and time. One new scenario (TL-011) records that the situation stays off the row.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | type-scale | — | Revert: the whole-app text bump (`lumiTextScale`) was tried and dropped, so remove its code and test and restore the theme as it was before this change |
| T002 | thought-card | — | One date-and-time format, the new row layout (situation removed, rating line with icon, gap before the date), updated list tests including TL-011 |
| T003 | thought-detail | T002 | Edit above Delete (centered, same width, smaller, with gaps), larger detail labels and values, updated detail tests |

## Impact

- **Code:** `lib/features/thoughts/logic/thought_date.dart` (two formats become one), `lib/features/thoughts/widgets/thought_row.dart`, `lib/features/thoughts/screens/thought_detail_screen.dart`, and the tests for the date format, the list and the detail. `lib/theme/app_theme.dart` and its test end with no net change (T001 removes the text-scale experiment).
- **Dependencies:** none added.
- **Specs:** `thought-list` gets a delta (two MODIFIED requirements, one new scenario).
- **Docs:** `GLOSSARY.md` does not change (Belief rating, Situation and Anxious thought are used as defined). `ARCHITECTURE.md` does not change.
- **Git:** all work stays on `experiment/flutter`; nothing is committed unless the user asks.

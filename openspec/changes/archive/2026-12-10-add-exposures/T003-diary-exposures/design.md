---
status: done
depends_on: [T002]
---

# Design

## Context

`DiaryScreen` scrolls one page holding `MonthCalendar` and `DayPanel` (the entry card). `diaryViewProvider` holds the shown month and selected day. T001 gave `ExposuresDao.watchDay`; T002 gave the sheet and the dialog. `confirmDelete` is the shared delete confirmation, and the thought card menu (`PopupMenuButton` with `MenuLabel` rows) is the pattern for a row menu. See proposal.md, the spec `exposures`, and the mockup frames "Diary: 8 December", "Diary, scrolled to Exposures", "Diary: no exposures", "Exposure row menu" and "Delete this exposure?".

## Goals / Non-Goals

**Goals:**
- An Exposures card under the day panel: its rows, its empty message, Add exposure, and Edit and Delete from a row menu.

**Non-Goals:**
- Markers on the calendar for days with exposures, and anything on the thought detail (T004).

## Decisions

- **A separate card, not part of the day panel**: `DayPanel` stays the diary entry. `ExposuresCard` is a second `Card.outlined` placed under it in `DiaryScreen`'s list, with the same horizontal margin and 8 above. That leaves the `diary-entry` spec untouched and lets a day show exposures with no entry (EX-006).
- **Card layout**: a title row "Exposures" (`titleMedium`) with the day's count muted at the right when there are rows; then the rows; then a full-width tonal Add exposure button (48 high, plus icon), the same button style as Add entry. With no rows, the message "No exposures this day." (`bodyMedium`, muted) sits where the rows would be.
- **Row**: an upper area with the situation (`bodySmall`, muted) over the anxious thought (`bodyMedium`, weight 500), tight together on the left, then, at the right, the score as a pill "9/10" (`secondaryContainer` fill, `onSecondaryContainer` text, bold, 28 high) and then the 48 by 48 `Exposure actions` menu; below it, the note on its own row in `bodyLarge` (the same size as a diary entry's text), 12 under the upper area, the same gap as between a diary entry's mood and its text. The note spans the full width of the card. Rows are separated by a 1 high `outlineVariant` divider, not boxed, to keep the card calm, with 16 of space above and below each line. The row is one `Semantics` node reading "<situation>. <thought>. 9 out of 10. <note>" with the menu kept reachable (EX-042).
- **Menu**: a `PopupMenuButton` with Edit (`editIcon`) and Delete (`deleteIcon`) items using `MenuLabel`, tooltip "Exposure actions" (EX-028, EX-045). Edit calls `showExposureDialog` with the saved values (EX-029). Delete calls `confirmDelete` with the title "Delete this exposure?" and the message "The exposure for 8 December 2026 will be deleted. This cannot be undone.", then `deleteExposure` (EX-031 to EX-035).
- **Add flow**: Add exposure runs the sheet, then the dialog for the result (new thought or existing exposure), then the stream refreshes the card. The day is the selected day's key.
- **Ordering and reads**: rows come from `watchDay(selectedKey)` through an `exposuresForDayProvider` family, so adding, editing and deleting reach the card without reopening, and editing a thought's text updates the rows (EX-037).
- **Spacing**: `DayPanel`'s bottom margin became 0 so the 8 gap between the two cards comes only from the Exposures card's top margin, as in the mockup.
- **A seeding rule for tests**: seeding a second thought while the app is mounted deadlocks Drift (the first write's stream refresh needs the test clock), so `DiaryTestApp` has a `seedDb` hook that runs before the app is mounted, in line with ARCHITECTURE.md's testing row.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Two cards plus the calendar make a long page on a day with many exposures] → The page already scrolls as one list; a long day is rare for one person.
- [A thought deleted while its sheet or dialog is open] → The save would fail the foreign key; the dialog treats a failed save like a cancel and the sheet reads the live list, so a stale thought disappears on the next emission.

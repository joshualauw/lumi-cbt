---
status: done
depends_on: [T001]
---

# Design

## Context

`AppShell` builds a four-item `NavigationBar`, and `buildRouter` has four `StatefulShellBranch`es (Thoughts, Exercises, Supplements, Settings). The bar is 64 high with `surfaceContainer` background. Screens are `ConsumerWidget`s over Drift stream providers (`thoughtsProvider` is the pattern). See proposal.md, the specs `diary-calendar` and `app-navigation`, and the mockup frames "Diary bar and calendar", "Calendar day states" and "Calendar on another month".

## Goals / Non-Goals

**Goals:**
- The Diary nav item (third of five) and route, and the Diary screen with the month grid, month stepping, Today, selection, mood emoji, future days muted, and the accessibility of all of these.

**Non-Goals:**
- The panel's content (T003) and writing entries (T004). The panel here shows only the selected day's date, so DC-003 can be checked.

## Decisions

- **Nav**: a new `NavigationDestination` "Diary" with `Icons.menu_book_outlined` and `Icons.menu_book`, placed third, between Exercises and Supplements. The router gets a `/diary` branch at index 2, so Supplements moves from 2 to 3 and Settings from 3 to 4. Nothing else in the code uses branch numbers; tests find items by label. Five items at the bar's 64 high fit at 360 wide (72 each, 11 label size), and AN-013 guards it.
- **Custom month grid, no calendar package**: the architecture prefers fewer dependencies and the look has to be matte and calm, which a package would fight. `MonthCalendar` builds the weeks from `month_grid.dart` (T001) with a `Table` of fixed-height rows (56). Cells are `DayCell`s.
- **Cell look**: a day number (`bodyMedium`) over the mood emoji (about 20 sp) when there is an entry, or over a placeholder when a day up to today has none: 😶 drawn through a greyscale `ColorFiltered` at 30% opacity, so it is colourless and cannot be read as one of the six moods (DC-008). Days after today show no placeholder (DC-034). The placeholder is decorative and excluded from semantics (DC-035). Selected: a filled rounded square in `secondaryContainer`. Today: a 1.5 outline in `primary`. Both can apply (DC-011). Future days use `onSurface` at 38% opacity and have no tap. The emoji is never the only signal for a screen reader.
- **Touch size**: the grid has 8 horizontal padding so at 360 wide a cell is about 49 by 56, above 48 (DC-028). Below 336 wide cells fall under 48 wide; accepted, as the app targets modern phones.
- **View state**: `DiaryViewController` (a Riverpod `Notifier`) holds the shown month and the selected day, initialised from an overridable clock (`diaryClockProvider`, default `DateTime.now`). Stepping a month changes only the shown month (DC-020); selecting a past or current day changes the selection; Today resets both. Next is disabled when the shown month equals the clock's month; Today shows when the shown month is not the current one or the selection is not today (DC-021, DC-022).
- **Data**: `monthEntriesProvider` is a stream family keyed by (year, month) that maps `day -> entry`, so a saved, changed or deleted entry reaches the grid without reopening (DC-025 to DC-027).
- **Semantics**: each cell is one `Semantics` button with the label "9 December 2026, Good" or "9 December 2026, no entry", `selected` when chosen and not enabled for future days. Previous and Next month are `IconButton`s with tooltips "Previous month" and "Next month" (48 by 48 by default).
- **Header**: "December 2026" in `titleMedium` between the two chevrons, with a Today `TextButton` before the chevrons when it applies. It is left out, not hidden, when it does not apply; the title is left aligned and the chevrons right aligned, so nothing shifts. Previous and Next month have a real 48 by 48 minimum size, because the default icon button is 40 wide and only pads its tap area.
- **Screen**: `DiaryScreen` titled "Diary" scrolls as one page (a `ListView`) so that T003's long entries can scroll under the calendar.
- **No deviation from ARCHITECTURE.md** apart from the new area, the feature folder and the custom grid, all for `/architect` at archive.

## Risks / Trade-offs

- [The app stays open past midnight, so "today" goes stale] → The clock is read when the screen builds and on Today; a stale day corrects itself the next time the user taps Today or reopens the app. Accepted for a personal app.
- [Selection kept across months can show a panel for a day that is not in the grid] → The panel names its date in full, so it is never ambiguous.

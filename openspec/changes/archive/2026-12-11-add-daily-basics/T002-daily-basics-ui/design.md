---
status: done
depends_on: [T001]
---

# Design

## Context

See `proposal.md` for motivation, `specs/daily-basics/spec.md` for behavioral requirements, and `T001-storage-and-backup/design.md` for the data model and DAO.

`DiaryScreen` (`lib/features/diary/screens/diary_screen.dart`) renders a vertical `ListView` containing `MonthCalendar`, `DayPanel`, and `ExposuresCard`. Editing a day's mood entry opens a dedicated route `/diary/:day/edit` (`DiaryEntryScreen`) that validates the date (<= today), reads the saved record once into form state, and returns to `/diary` on save.

## Goals / Non-Goals

**Goals:**
- Render `DailyBasicsCard` on `DiaryScreen` directly below `DayPanel` and above `ExposuresCard` (default vertical stack).
- Show compact empty and filled states with muted placeholders for unlogged items, plus edit and delete actions matching `DayPanel`.
- Provide a dedicated `DailyBasicsScreen` at `/diary/:day/basics` with all three sections (Sleep half-hour slider `1.0–12.0` with unset state + Clear, Movement `None`/`Light`/`Active` boxes, Eating `Bad`/`Okay`/`Good` boxes, and an optional note field for each).
- Meet Lumi's accessibility and theme guard rules (no hard-coded colors outside `lib/theme/`, 48dp touch targets, semantic labels).

**Non-Goals:**
- Do not implement the alternative segmented-tabs / swipeable Diary layout in Flutter code or tests; that layout exists only in `mockup.html` as `(alternative)` for visual review.

## Decisions

1. **Card layout on `DiaryScreen` (vertical default)**
   - **Decision:** Insert `DailyBasicsCard` between `DayPanel` and `ExposuresCard` in `DiaryScreen`'s `ListView`.
   - **Visual layout when filled:** Header row (`Daily basics` + `EditIconButton` + `DeleteIconButton`), followed by three rows (`Sleep`, `Movement`, `Eating`) separated by subtle spacing/dividers. Each row displays an icon + label on the left and a value pill on the right (or muted `Not logged` text when unset). When an item has a non-empty note, the note renders directly beneath that item.
   - **Visual layout when empty:** Header (`Daily basics`), muted `"Nothing logged for this day."`, and full-width tonal `FilledButton.tonalIcon` (`Log daily basics`).
   - **Rationale:** Matches `DayPanel` and `ExposuresCard` conventions while keeping Mood and Daily basics visible together when browsing past days.

2. **Dedicated route `/diary/:day/basics` (`DailyBasicsScreen`)**
   - **Decision:** Mirror `DiaryEntryScreen` — guard invalid/future dates, watch `dayDailyBasicsProvider(day)` to load initial data once into stateful controllers, and `popOrGo(context, '/diary')` on save.
   - **Rationale:** Three sections with three text fields need comfortable vertical scrolling and keyboard handling (`ScrollViewKeyboardDismissBehavior.onDrag`), which a modal dialog or bottom sheet would cramp.

3. **Unset Sleep slider (`1.0–12.0`, `0.5` steps, `22` divisions)**
   - **Decision:** Build a small reusable `SleepSlider` widget in `lib/features/diary/widgets/` modeled after `RatingPicker`'s unset-slider pattern. When `value == null`, display `"Not set"` and muted track styling with the thumb parked at `7.0`; touching or dragging immediately sets the value and reveals a `Clear` `TextButton` (min 48dp height) to reset back to `null`.
   - **Rationale:** Keeps Sleep genuinely optional without requiring a separate checkbox/switch before sliding.

4. **Tap-to-deselect `ChoiceBoxes` for Movement and Eating**
   - **Decision:** Reuse `ChoiceBoxes<T>` from `lib/shared/choice_boxes.dart`. In `DailyBasicsScreen`'s `onChanged`, toggle to `null` when the tapped option equals the current value (`next == _movement ? null : next`).
   - **Rationale:** Reuses the existing accessible 48dp widget with zero changes to `ChoiceBoxes` itself.

5. **Save button enablement**
   - **Decision:** When creating a new log (`existing == null`), disable `Save` until at least one value or non-whitespace note is present. When editing an existing log (`existing != null`), keep `Save` enabled even if all fields are cleared so saving deletes the row cleanly (`BA-016`).
   - **Rationale:** Prevents accidentally saving a blank record on add, while allowing full clearing on edit.

6. **Delete confirmation**
   - **Decision:** Use `confirmDelete` from `lib/shared/delete_action.dart` with title `"Delete daily basics?"` and message `"The daily basics for ${formatDayShort(day)} will be deleted. This cannot be undone."`
   - **Rationale:** Matches `DayPanel` and `ExposuresCard` delete confirmations verbatim.

7. **ARCHITECTURE.md alignment**
   - No deviations from `ARCHITECTURE.md`. All widgets use Material 3 tokens from `Theme.of(context).colorScheme` and `Spacing` (zero hard-coded colors).

## Risks / Trade-offs

- **[Three text fields on one screen]** -> Use compact `minLines: 1, maxLines: 3` outlined `TextField`s and `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` so scrolling stays effortless.
- **[Theme guard test]** -> Verify `test/theme/` passes with zero hard-coded colors and `mockup.html` tokens matching the generated light and dark schemes.

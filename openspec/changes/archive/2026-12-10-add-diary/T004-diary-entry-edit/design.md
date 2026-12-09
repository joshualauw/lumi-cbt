---
status: done
depends_on: [T003]
---

# Design

## Context

Edit screens in the app (thought edit, Things I like edit) are separate routes outside the shell with a back arrow, a form, and a full-width Save; required fields show an error under the field when Save is tapped, using plain Dart validators. `editIcon` lives in `lib/shared/edit_action.dart`. See proposal.md, the spec `diary-entry`, and the mockup frames "Add entry", "Edit entry", "Mood not chosen" and "Long text".

## Goals / Non-Goals

**Goals:**
- Adding and editing one day's entry on its own screen, with a required mood and optional text, for any day up to today, and the pencil and Add entry buttons that open it.

**Non-Goals:**
- No unsaved-changes prompt, no draft saving, no length limit on the text.

## Decisions

- **Route and screen**: `/diary/:day/edit`, outside the shell like the thought edit route, shown by `DiaryEntryScreen(day)`. A day that does not parse or is after today closes the screen back to `/diary` from the screen itself (not a router redirect, because the check needs the diary clock), so a bad link never opens a form. The title is "Add entry" when the day has no entry and "Edit entry" when it has one. The date follows in `titleMedium` (DN-010, DN-011).
- **Why a separate screen and not an inline form**: the keyboard would cover most of a calendar screen, and the app already edits on separate screens.
- **`MoodPicker`**: a row of six 48 by 48 buttons, each an emoji at 28 sp. The chosen one gets a `secondaryContainer` circle and the chosen mood's name shows in text under the row, so the choice is not told by the highlight or the emoji alone (DN-032). Each button is one `Semantics` node "Good" with `selected` (DN-031). Only one can be chosen (DN-017).
- **Text field**: outlined, labelled "What happened", at least five lines and growing, multi-line keyboard and sentence capitalisation. No counter, no limit (DN-020, DN-033).
- **Validation**: `validateMood(Mood?)` in `logic/` returns "Pick a mood" or null; it shows under the picker in the error colour on Save, and nothing is saved (DN-014). The text is trimmed; spaces only saves as empty (DN-015).
- **Save**: a full-width `FilledButton` (DN-019) calls `saveEntry(day, mood.value, text.trim())` and pops back to Diary. The Diary's selected day is the day being edited, so it stays selected (DN-012). Leaving by back changes nothing (DN-018).
- **Loading an existing entry**: the form fills its controllers once from `dayEntryProvider(day)` when the first value arrives, and never overwrites what the user has typed.
- **Wiring**: T003's panel gets the pencil (for an entry) and Add entry (for an empty day), both pushing the route.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Opening the form for a day that gains an entry elsewhere] → Not possible in a single-user, single-screen app.
- [Six 48 wide buttons need 288, within the 328 content width] → Verified by the mockup; the row uses `MainAxisAlignment.spaceBetween`.

# Proposal

## Why

The CBT workbook's *Talking with Others* (p. 29) and *People Around Me* (p. 86–88) worksheets help map out the people in the user's life, how comfortable it feels to talk with each person, and what feels doable to say or ask for help. Combining both into one standalone Supplement gives the user a living social-comfort map to revisit and share with their therapist without tying it to a single anxious thought.

## What Changes

- Add **People around me** as the third Supplement in the Supplements area (after `Coping kit` and `Things I like about me`), with a group icon, the hint `"People in your life and how easy it feels to talk with them"`, and an info sheet explaining what it holds.
- Add the **People around me** list screen (`/supplements/people-around-me/open`) showing people grouped under section headings in fixed order — **`Family`**, **`Friends`**, **`Work`**, **`Community`**, **`Others`** (hiding empty groups) — each card displaying the person's name, comfort score (`1/5`–`5/5`, higher = more comfortable, with no word labels), optional notes, and an ellipsis menu (`Edit`, `Delete`).
- Add a dedicated **Add / Edit person** form screen (`/supplements/people-around-me/open/add` and `/supplements/people-around-me/open/:id/edit`) with required **Name**, required **Group** chips (`Family`, `Friends`, `Work`, `Community`, `Others`), required **Comfort level** slider (`1–5` whole numbers, `Low` to `High`, starting unset), optional **Notes**, and full-width **Save**.
- Store entries in the existing `supplement_items` table under key `people_around_me` (name in `title`, structured `{group, comfort, notes}` JSON in `details`), so Backup export/import and Delete everything work automatically without a schema migration.

## Capabilities

### New Capabilities

- `people-around-me`: Lets the user keep a living list of people in their life grouped by relationship (`Family`, `Friends`, `Work`, `Community`, `Others`), each with a 1–5 comfort level (higher = more comfortable) and optional notes, and add, edit, or delete them over time.

### Modified Capabilities

- `supplement-list`: List `People around me` as the third supplement card after `Things I like about me`.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | `people-around-me` | — | Add `People around me` domain model/codec, catalog entry, grouped list screen, add/edit person screen, routes, and unit/widget/backup round-trip tests. |

## Impact

- **Users affected (GLOSSARY.md):** Me (the user), Therapist (sees the user's social-comfort map).
- **Features affected (GLOSSARY.md):** Supplements.
- **Code affected:**
  - `lib/features/supplements/logic/` (`supplement_keys.dart`, new `people_around_me.dart` model + JSON codec).
  - `lib/features/supplements/providers/supplement_providers.dart` (`peopleAroundMeProvider`).
  - `lib/features/supplements/widgets/` (`supplement_catalog.dart`, new `person_card.dart`).
  - `lib/features/supplements/screens/` (new `people_around_me_screen.dart`, new `person_form_screen.dart`).
  - `lib/app/router.dart` (routes for `/supplements/people-around-me/open/add` and `/supplements/people-around-me/open/:id/edit`).
  - `test/features/supplements/` (unit, widget, supplement list, and backup round-trip tests).
- **Out of scope:** Word labels for comfort scores, custom free-text groups, linking people to Thoughts or Diary entries, and new database tables/migrations.
- **Foundation docs:**
  - `GLOSSARY.md`: **Yes** — add `People around me` to Starter supplements (and update `Supplements` feature row) via `/domain-expert` after archive.
  - `ARCHITECTURE.md`: **No** — reuses existing `supplement_items` storage, `go_router`, Riverpod, and Material 3 components with no architectural change.
- **UI / Mockup:** **Yes** — `mockup.html` is expected, showing the Supplements list with the third card, the People around me empty & grouped list states, the Add/Edit person form, and the delete confirmation dialog.

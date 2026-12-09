# Proposal

## Why

Lumi's Glossary promises supplements: standalone activities from the book that the user fills in and keeps, never tied to a thought. None exists yet, and the app has nowhere to put one. Building the Supplements area and its first supplement, the Coping kit, together proves the foundation on something real and gives the user a place to keep what helps when they feel anxious.

## What Changes

- **Navigation:** a fourth bottom-bar item, **Supplements**, sits between Exercises and Settings (Thoughts, Exercises, Supplements, Settings), with a spa icon.
- **Supplements area:** a title bar "Supplements" and a card per supplement, in the same look as the Exercises cards (icon in a tonal circle, name, one-line hint, chevron). For now there is one card, Coping kit. Tapping a card opens that supplement's **intro page**, which is always shown, then **Open** leads into the supplement. A shared card widget and a shared intro layout replace the copies in Exercises, so a new supplement is one catalog entry.
- **Coping kit:** a screen with a list of coping method cards, newest first. Each card shows the method's name and its details in full, never cut off. A floating action button opens an **Add coping method** dialog with a short required name and optional multi-line details. A card's ellipsis menu has **Edit** (the same dialog, prefilled) and **Delete** (asks first). An empty kit shows a short invitation.
- **Data:** a new generic `supplement_items` table (schema 6 to 7). Coping methods are rows in it, not tied to any thought.
- **Backup and Delete everything:** the backup file carries the coping methods, and importing replaces them with the rest. A backup made before this change still imports, with an empty kit. Delete everything also removes coping methods, so its modal and the Settings tile say so.
- **Not in this change:** pinning supplements on a home page (a later idea), other supplements, reordering coping methods.

## Capabilities

### New Capabilities

- `supplement-list`: the Supplements area, its cards and each supplement's always-shown intro page.
- `coping-kit`: the Coping kit screen, its list, empty state, add, edit and delete of coping methods.

### Modified Capabilities

- `app-navigation`: four bottom-bar items, with Supplements before Settings.
- `data-backup`: the backup carries coping methods, reads them as optional so older files import, validates them, and import replaces them.
- `delete-everything`: the modal and the wipe cover coping methods.
- `settings`: the Delete everything tile description names coping methods.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | supplement-items-data | — | `supplement_items` table and migration, its DAO, backup and Delete everything integration with the optional-list rule |
| T002 | supplements-area | T001 | Shared card and intro widgets, the supplement catalog, the fourth bar item, the Supplements list, the intro page and a Coping kit screen that lists methods and shows the empty state |
| T003 | coping-method-add | T002 | The floating button, the Add coping method dialog and its rules |
| T004 | coping-method-edit-delete | T003 | The card menu, Edit with the same dialog, and Delete with confirmation |

The list-and-empty-state of the Coping kit moves into T002, so the intro's Open leads to a real screen as soon as the area exists. T003 and T004 then add writing to it.

## Impact

- **Users and features** (GLOSSARY.md): Me; the Supplements feature, with Coping kit as its first supplement. Therapist view unchanged.
- **Out of scope**: pinning supplements on a home page, the "25 things I like about myself" supplement, reordering, search, sharing a kit, and any link between a coping method and a thought.
- **Code**: new `lib/features/supplements/`; a new `lib/db/tables/supplement_items.dart` and `lib/db/daos/supplement_items_dao.dart`; `backup_dao.dart` and `backup_codec.dart`; the Storage section and Delete everything text; `lib/app/` router and bottom bar; two new shared widgets in `lib/shared/` used by Exercises and Supplements. Tests mirror these under `test/`.
- **Data**: schema 6 to 7 adds a table and an index, so existing data is untouched. The backup format stays version 1, with the new list optional on read.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: a new term Coping method (a short name for something that helps when anxious, with details of what it is); Coping kit becomes built and is described as a list of coping methods; the Supplement meaning stays; the Delete everything and Backup terms mention coping methods.
- **ARCHITECTURE.md**: will change at archive, through `/architect`. Proposed: the Storage section notes the `supplement_items` table; the Structure comment adds `supplements` to the features; the UI Areas row says four top-level areas, Thoughts, Exercises, Supplements and Settings.
- **UI**: yes, so `mockup.html` is expected. It covers the four-item bar, the Supplements list, the intro page, the empty and filled Coping kit, the add and edit dialogs with their error state, the card menu, the delete confirmation, and the updated Delete everything modal and Settings tile.

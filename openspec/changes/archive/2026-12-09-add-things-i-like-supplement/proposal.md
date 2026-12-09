# Proposal

## Why

The Supplements area has one supplement, the Coping kit. The glossary lists a second, "25 things I like about myself", from the book. Twenty-five lines is a lot to ask of someone who finds the workbook boring, so this change builds it with a limit of ten, as **Things I like about myself**. It also uses the moment to fix wording that only named coping methods, now that supplements are more than one.

## What Changes

- **New supplement:** a Things I like about myself card in the Supplements area, after the Coping kit, with the same always-shown intro and an Open button.
- **View screen:** a read-only list of up to **10** lines, numbered 1 to 10, each shown in full, with "n of 10" and a pencil Edit icon in the app bar. With nothing written yet it shows a short invitation and a Start writing button instead.
- **Edit screen:** a separate screen like the Detective clue list: one numbered text field per line with an X to remove it, an Add button and a full-width Save. Blank lines are dropped on Save, lines are kept in the order written, and an empty list is allowed. Leaving without saving changes nothing.
- **The limit:** no more than 10 lines can be added. At 10 rows the Add button is disabled, and Save never stores more than 10.
- **Shared field:** the clue list becomes a shared line-list field with its labels and a maximum as parameters. Detective keeps working and looking the same.
- **Data:** no new table. Each line is a `supplement_items` row with its text in `title`. The list is read oldest first (the Coping kit stays newest first), and saving replaces the supplement's rows in one step so their order is kept.
- **Wording:** Delete everything's modal, the Settings tile and the backup specs say "supplements" where they said "coping methods".
- **Backup:** nothing changes in the file format. The lines ride in the existing `supplementItems` list and come back in order.

## Capabilities

### New Capabilities

- `things-i-like`: the view screen, its empty state, the edit screen, the limit of ten, and accessibility.

### Modified Capabilities

- `supplement-list`: a second card, Things I like about myself, listed after the Coping kit.
- `delete-everything`: the modal and the wipe say supplements, and the lines are cleared too.
- `settings`: the Delete everything tile description says supplements.
- `data-backup`: the backup wording says supplement items, and the lines survive an export, a wipe and an import in order.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | line-list-field | — | Extract `ClueListField` into a shared line-list field with a maximum and parameterised labels; Detective unchanged |
| T002 | things-i-like-view | T001 | Supplement key, oldest-first listing, catalog card and intro, routes, and the read-only numbered view with its counter and empty message |
| T003 | things-i-like-edit | T002 | The pencil, Start writing, the edit screen on the shared field, the replace-in-order save and the limit of ten |
| T004 | supplements-wording | T003 | Delete everything modal and tile say supplements, the specs follow, and the round-trip and wipe checks cover both supplements |

T002 shows the empty message without its button and no pencil, because there is nowhere to write yet; T003 adds both.

## Impact

- **Users and features** (GLOSSARY.md): Me; the Supplements feature, with a second supplement.
- **Out of scope**: reordering lines, a per-line delete confirmation, an unsaved-changes prompt, longer lists, sharing the list, and pinning supplements on a home page.
- **Code**: `lib/shared/` (a new line-list field), `lib/features/exercises/widgets/clue_list_field.dart` (a thin wrapper), `lib/features/supplements/` (key, catalog entry, view and edit screens, providers, logic), `lib/db/daos/supplement_items_dao.dart` (oldest-first listing and replace), the Delete everything text in `lib/features/settings/`, and `lib/app/router.dart` for the edit route. Tests mirror these under `test/`.
- **Data**: none changes in the schema, so no migration. The backup format stays version 1.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: the starter supplement "25 things I like about myself" becomes "Things I like about myself", described as up to ten lines the user likes about themselves, and it is marked built; the Backup and Delete everything terms say "supplement" instead of "coping method".
- **ARCHITECTURE.md**: no change expected.
- **UI**: yes, so `mockup.html` is expected. It covers the Supplements list with two cards, the intro, the view with lines, the empty view, the edit screen and its state at ten, the updated Delete everything modal and the Settings tile.

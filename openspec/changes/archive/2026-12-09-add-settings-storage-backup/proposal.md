# Proposal

## Why

Lumi keeps personal mental-health entries only on the phone, with Android cloud backup switched off. Today there is no way to move that data to another phone, keep a copy before reinstalling, or wipe it. ARCHITECTURE.md lists the manual backup as Deferred and waiting on a file format and a save location. A Settings area, starting with Storage, is the place for it, and it is also where "delete everything" belongs.

## What Changes

- A third bottom-bar item, **Settings**, opens a Settings screen. The app still opens on Thoughts.
- Settings is one screen. It starts with a **Storage** section (a small label, then plain list tiles with an icon, a title and a two-line description, no card) with three actions in this order: **Export data**, **Import data**, **Delete everything**.
- **Export data** opens Android's save dialog and writes one JSON backup file with every thought, belief rating and exercise record. Nothing is changed or sent anywhere.
- **Import data** opens Android's file dialog, checks the chosen file (it is a Lumi backup, of a supported `formatVersion`, with sound data), then asks before it **replaces everything** on the phone with the file's contents, all in one step. A bad or cancelled import changes nothing.
- **Delete everything** asks first, then removes every thought, rating and exercise record in one step.
- Each of the two confirmations is a short modal: Import says what will be replaced and Delete everything follows the app's delete confirmation. Neither repeats advice to export first; Export is on the same screen.
- The delete-actions rule that every delete is an app-bar trash icon gets one stated exception: Delete everything is a labelled button.

## Capabilities

### New Capabilities

- `settings`: the Settings screen, its Storage section of plain list tiles and the three actions' look and accessibility.
- `data-backup`: the JSON backup file, exporting it, and importing it with validation, confirmation and an all-or-nothing replace.
- `delete-everything`: confirming and carrying out a full wipe of the user's data.

### Modified Capabilities

- `app-navigation`: the bottom bar has three items, Thoughts, Exercises and Settings.
- `delete-actions`: Delete everything is the one delete that is a labelled button, not an app-bar trash icon.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | settings-screen-and-navigation | — | Third bottom-bar item, `/settings` route, Settings screen with the Storage section of three plain tiles (disabled until their ticket wires them) |
| T002 | backup-export | T001 | Backup DAO read, JSON backup codec, `file_picker` save behind a small service, Export data flow |
| T003 | backup-import | T002 | Parse and validate a backup, the Replace confirmation modal, atomic replace in a DAO transaction, Import data flow |
| T004 | delete-everything | T002 | Delete-all DAO transaction and the Delete everything flow with the delete confirmation |

## Impact

- **Users and features** (GLOSSARY.md): Me. A new Settings area, not tied to a thought. The therapist export stays deferred; a backup is a different thing.
- **Out of scope**: merging a backup into existing data; encrypting or password-protecting the file; automatic or scheduled backups; the therapist export (PDF or readable); other Settings sections; a dark theme setting; sharing the file through a share sheet.
- **Code**: a new `lib/features/settings/` feature (`screens/`, `widgets/`, `providers/`, `logic/`), a new `lib/db/daos/backup_dao.dart` for the whole-database read, replace and wipe, router and bottom bar edits in `lib/app/`, and a new dependency `file_picker`. Tests mirror these under `test/`.
- **Data**: none changes in the schema, so no migration. Import and delete rewrite rows; export reads them.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. Proposed: a Settings feature row; terms Backup (the complete file that restores everything, as opposed to the deferred therapist export), Export, Import and Delete everything; Import replaces and never merges.
- **ARCHITECTURE.md**: will change at archive, through `/architect`. Proposed: `file_picker` in Libraries; the Storage Sync / backup row records the manual JSON backup (format `formatVersion` 1, saved and opened through Android dialogs, replace-only import); the Structure and UI notes say three top-level areas; the Open row "Manual export / import backup" is closed. The "Export file for the therapist" item stays Deferred.
- **UI**: yes, so `mockup.html` is expected. It covers the Settings screen, the Storage section as plain list tiles with their icons, the Import and Delete everything confirmation modals, and the result messages.

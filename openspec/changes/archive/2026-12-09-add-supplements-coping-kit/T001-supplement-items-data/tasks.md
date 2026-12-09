# Tasks

## 1. Table, migration and DAO

- [x] 1.1 [feat] Add `lib/db/tables/supplement_items.dart` with the columns and the supplement index from the design, register it in `AppDatabase`, set `schemaVersion` to 7 with a `from6To7` step that creates the table and the index, then run `dart run drift_dev make-migrations` and `dart run build_runner build`; verify `drift_schemas/default/drift_schema_v7.json`, the steps file and the generated files are written and `flutter analyze` is clean
- [x] 1.2 [feat] Add `lib/db/daos/supplement_items_dao.dart` with `watchItems`, `addItem`, `updateItem` and `deleteItem` as in the design, register it on `AppDatabase` and rebuild; verify `flutter analyze` is clean
- [x] 1.3 [test] Add `test/db/supplement_items_dao_test.dart` and a v6 to v7 case in `test/db/app_database_migration_test.dart`: items of one supplement are listed newest first with ties by id and another supplement's items are not mixed in, an update changes title, details and updatedAt but not the created time or the place in the list, a delete removes one item, deleting a thought leaves items alone, and a v6 database upgrades to 7 keeping every thought, rating and record; verify the tests pass (covers CK-001, CK-022, CK-030)

## 2. Backup and Delete everything

- [x] 2.1 [feat] In `backup_dao.dart` add `supplementItems` to `DatabaseSnapshot` (default empty) and to `readAll`, `replaceAll` and `deleteAll`; verify `flutter analyze` is clean
- [x] 2.2 [feat] In `backup_codec.dart` write the `supplementItems` list and read it as optional with the checks in the design; verify `flutter analyze` is clean
- [x] 2.3 [test] Update `test/db/backup_dao_test.dart`, `test/features/settings/logic/backup_codec_test.dart` and `test/helpers/backup_files.dart`: an export has four lists, a round trip keeps coping methods, replaceAll swaps them with everything else and rolls back together on failure, deleteAll empties them, a file with no `supplementItems` imports with none, an item with no details gets empty details, an item with no title, a wrong type or a repeated id is damaged, and an item of an unknown supplement is kept; verify the tests pass (covers DB-007, DB-009, DB-024, DB-027, DB-028, DB-029, DB-030, DB-031, DV-008, DV-010)
- [x] 2.4 [feat] Change the Delete everything tile description in `storage_section.dart` and the confirmation message in `settings_screen.dart` to the wording in the design, matching the mockup frames "Delete everything modal" and "Settings"; verify `flutter analyze` is clean
- [x] 2.5 [test] Update `test/features/settings/screens/` (`settings_screen_test.dart`, `delete_everything_test.dart`, `import_test.dart`): the tile and the modal name coping methods, Delete everything empties seeded coping methods, an import replaces them, and a backup without the list still imports; verify the tests pass (covers SE-004, DV-002, DV-010, DB-027, DB-030)
- [x] 2.6 [test] Run `flutter analyze` and the whole `flutter test` suite; verify both pass

## Workflow follow-up

- Archive the change once all four tickets are done; GLOSSARY.md and ARCHITECTURE.md are updated at archive through `/domain-expert` and `/architect`, never by a task.

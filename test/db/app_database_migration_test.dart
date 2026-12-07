import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';

import '../drift/default/generated/schema.dart';
import '../drift/default/generated/schema_v1.dart' as v1;

const _listTables =
    "SELECT name FROM sqlite_master WHERE type = 'table' "
    "AND name NOT LIKE 'sqlite_%'";

Future<Set<String>> _tableNames(GeneratedDatabase db) async {
  final rows = await db.customSelect(_listTables).get();
  return rows.map((row) => row.read<String>('name')).toSet();
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('a version 1 database upgrades to 2 with both tables', () async {
    final schema = await verifier.schemaAt(1);

    final oldDb = v1.DatabaseAtV1(schema.newConnection());
    expect(await _tableNames(oldDb), isEmpty);
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 2);

    expect(await _tableNames(db), {'thoughts', 'belief_ratings'});
  });

  test('a fresh version 2 database has the same tables', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await _tableNames(db), {'thoughts', 'belief_ratings'});
  });

  test('foreign keys are switched on when the database opens', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final rows = await db.customSelect('PRAGMA foreign_keys').get();

    expect(rows.single.read<int>('foreign_keys'), 1);
  });
}

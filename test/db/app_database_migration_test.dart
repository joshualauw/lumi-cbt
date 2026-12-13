import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

import '../drift/default/generated/schema.dart';
import '../drift/default/generated/schema_v1.dart' as v1;
import '../drift/default/generated/schema_v2.dart' as v2;
import '../drift/default/generated/schema_v3.dart' as v3;
import '../drift/default/generated/schema_v4.dart' as v4;
import '../drift/default/generated/schema_v5.dart' as v5;
import '../drift/default/generated/schema_v6.dart' as v6;
import '../drift/default/generated/schema_v7.dart' as v7;
import '../drift/default/generated/schema_v8.dart' as v8;
import '../drift/default/generated/schema_v10.dart' as v10;
import '../drift/default/generated/schema_v11.dart' as v11;
import '../drift/default/generated/schema_v12.dart' as v12;
import '../drift/default/generated/schema_v9.dart' as v9;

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

  test('a version 2 database upgrades to 3 and keeps its thoughts', () async {
    final schema = await verifier.schemaAt(2);

    final oldDb = v2.DatabaseAtV2(schema.newConnection());
    await oldDb.customStatement(
      'INSERT INTO thoughts (situation, anxious_thought, created_at, '
      "updated_at) VALUES ('Before the exam', 'I will fail', 1000, 1000)",
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 3);

    expect(await _tableNames(db), {
      'thoughts',
      'belief_ratings',
      'exercise_records',
    });
    final thoughts = await db.customSelect('SELECT * FROM thoughts').get();
    expect(thoughts, hasLength(1));
    expect(thoughts.single.read<String>('anxious_thought'), 'I will fail');
  });

  test(
    'a version 3 database upgrades to 4 and keeps all of its data',
    () async {
      final schema = await verifier.schemaAt(3);

      final oldDb = v3.DatabaseAtV3(schema.newConnection());
      await oldDb.customStatement(
        'INSERT INTO thoughts (id, situation, anxious_thought, created_at, '
        "updated_at) VALUES (1, 'Before the exam', 'I will fail', 1000, 1500), "
        "(2, 'At the party', 'Nobody likes me', 2000, 2000)",
      );
      await oldDb.customStatement(
        'INSERT INTO belief_ratings (thought_id, value, created_at) '
        'VALUES (1, 7, 1000), (2, 5, 2000)',
      );
      await oldDb.customStatement(
        'INSERT INTO exercise_records (thought_id, exercise, answers, '
        "created_at, updated_at) VALUES (1, 'detective', '{}', 3000, 3000)",
      );
      await oldDb.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 4);

      final thoughts = await db
          .customSelect(
            'SELECT id, situation, created_at, updated_at, happened_at '
            'FROM thoughts ORDER BY id',
          )
          .get();
      expect(thoughts, hasLength(2));
      for (final row in thoughts) {
        // Every thought happened when it was saved.
        expect(row.read<int>('happened_at'), row.read<int>('created_at'));
      }
      expect(thoughts.first.read<int>('happened_at'), 1000);
      expect(thoughts.last.read<int>('happened_at'), 2000);
      // Nothing else about them moved.
      expect(thoughts.first.read<String>('situation'), 'Before the exam');
      expect(thoughts.first.read<int>('updated_at'), 1500);

      // The rebuilt table did not take its children with it.
      final ratings = await db
          .customSelect('SELECT * FROM belief_ratings')
          .get();
      expect(ratings, hasLength(2));
      final records = await db
          .customSelect('SELECT * FROM exercise_records')
          .get();
      expect(records, hasLength(1));
      expect(records.single.read<String>('exercise'), 'detective');
    },
  );

  test('a fresh database has the same tables', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await _tableNames(db), {
      'thoughts',
      'belief_ratings',
      'exercise_records',
      'supplement_items',
      'diary_entries',
      'exposures',
      'exposure_comparisons',
      'app_settings',
      'daily_basics',
    });
  });

  test('foreign keys are switched on when the database opens', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final rows = await db.customSelect('PRAGMA foreign_keys').get();

    expect(rows.single.read<int>('foreign_keys'), 1);
  });

  // TC-043
  test('a version 4 database upgrades to 5 and keeps every thought with no '
      'priority', () async {
    final schema = await verifier.schemaAt(4);

    final oldDb = v4.DatabaseAtV4(schema.newConnection());
    await oldDb.customStatement(
      'INSERT INTO thoughts (id, situation, anxious_thought, happened_at, '
      "created_at, updated_at) VALUES (1, 'Before the exam', 'I will fail', "
      "1000, 1000, 1500), (2, 'At the party', 'Nobody likes me', 2000, 2000, "
      '2000)',
    );
    await oldDb.customStatement(
      'INSERT INTO belief_ratings (thought_id, value, created_at) '
      'VALUES (1, 7, 1000), (2, 5, 2000)',
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 5);

    final thoughts = await db.thoughtsDao.watchThoughts().first;
    expect(thoughts, hasLength(2));
    expect(thoughts.map((t) => t.priority), [null, null]);
    expect(thoughts.map((t) => t.currentRating).toSet(), {7, 5});
    expect(thoughts.last.situation, 'Before the exam');
  });

  test(
    'a version 5 database upgrades to 6, dropping only happened_at',
    () async {
      final schema = await verifier.schemaAt(5);

      final oldDb = v5.DatabaseAtV5(schema.newConnection());
      await oldDb.customStatement(
        'INSERT INTO thoughts (id, situation, anxious_thought, happened_at, '
        "priority, created_at, updated_at) VALUES "
        "(1, 'Before the exam', 'I will fail', 400, 'high', 1000, 1500), "
        "(2, 'At the party', 'Nobody likes me', 2000, NULL, 2000, 2000)",
      );
      await oldDb.customStatement(
        'INSERT INTO belief_ratings (thought_id, value, created_at) '
        'VALUES (1, 7, 1000), (1, 4, 1200), (2, 5, 2000)',
      );
      await oldDb.customStatement(
        'INSERT INTO exercise_records (thought_id, exercise, answers, '
        "created_at, updated_at) VALUES (1, 'detective', '{\"statement\":\"x\"}', "
        '1100, 1100)',
      );
      await oldDb.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 6);

      final columns = await db
          .customSelect('PRAGMA table_info(thoughts)')
          .get();
      expect(columns.map((c) => c.read<String>('name')), [
        'id',
        'situation',
        'anxious_thought',
        'priority',
        'created_at',
        'updated_at',
      ]);
      // Read the tables directly: the database is only at version 6 here.
      final thoughts = await db.select(db.thoughts).get();
      final ratings = await db.select(db.beliefRatings).get();
      final records = await db.select(db.exerciseRecords).get();
      expect(thoughts, hasLength(2));
      final first = thoughts.firstWhere((t) => t.id == 1);
      expect(first.situation, 'Before the exam');
      expect(first.anxiousThought, 'I will fail');
      expect(first.priority, ThoughtPriority.high);
      expect(first.createdAt, 1000);
      expect(first.updatedAt, 1500);
      expect(thoughts.firstWhere((t) => t.id == 2).priority, isNull);
      expect(ratings.map((r) => r.value), [7, 4, 5]);
      expect(records.single.answers, '{"statement":"x"}');
      // The newest saved is listed first.
      final listed = await db.thoughtsDao.watchThoughts().first;
      expect(listed.map((t) => t.id), [2, 1]);
    },
  );

  test('a version 6 database upgrades to 7, adding supplement items', () async {
    final schema = await verifier.schemaAt(6);

    final oldDb = v6.DatabaseAtV6(schema.newConnection());
    await oldDb.customStatement(
      'INSERT INTO thoughts (id, situation, anxious_thought, priority, '
      "created_at, updated_at) VALUES (1, 'Before the exam', 'I will fail', "
      "'high', 1000, 1500)",
    );
    await oldDb.customStatement(
      'INSERT INTO belief_ratings (thought_id, value, created_at) '
      'VALUES (1, 7, 1000)',
    );
    await oldDb.customStatement(
      'INSERT INTO exercise_records (thought_id, exercise, answers, '
      "created_at, updated_at) VALUES (1, 'detective', '{}', 1100, 1100)",
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 7);

    expect(await _tableNames(db), contains('supplement_items'));
    // Read the tables directly: the database is only at version 7 here, so
    // the backup read, which includes the diary, cannot run yet.
    final thoughts = await db.select(db.thoughts).get();
    final ratings = await db.select(db.beliefRatings).get();
    final records = await db.select(db.exerciseRecords).get();
    expect(thoughts.single.situation, 'Before the exam');
    expect(ratings.single.value, 7);
    expect(records.single.exercise, 'detective');
    await db.supplementItemsDao.addItem(supplement: 'coping_kit', title: 'x');
    expect(
      await db.supplementItemsDao.watchItems('coping_kit').first,
      hasLength(1),
    );
  });

  test('a version 7 database upgrades to 8, adding diary entries', () async {
    final schema = await verifier.schemaAt(7);

    final oldDb = v7.DatabaseAtV7(schema.newConnection());
    await oldDb.customStatement(
      'INSERT INTO thoughts (id, situation, anxious_thought, priority, '
      "created_at, updated_at) VALUES (1, 'Before the exam', 'I will fail', "
      "'high', 1000, 1500)",
    );
    await oldDb.customStatement(
      'INSERT INTO belief_ratings (thought_id, value, created_at) '
      'VALUES (1, 7, 1000)',
    );
    await oldDb.customStatement(
      'INSERT INTO supplement_items (supplement, title, details, created_at, '
      "updated_at) VALUES ('coping_kit', 'Walk', '', 1200, 1200)",
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 8);

    expect(await _tableNames(db), contains('diary_entries'));
    // Read the tables directly: the database is only at version 8 here, so
    // the backup read, which includes exposures, cannot run yet.
    expect(
      (await db.select(db.thoughts).get()).single.situation,
      'Before the exam',
    );
    expect((await db.select(db.beliefRatings).get()).single.value, 7);
    expect((await db.select(db.supplementItems).get()).single.title, 'Walk');
    expect(await db.select(db.diaryEntries).get(), isEmpty);
    await db.diaryEntriesDao.saveEntry(day: '2026-12-08', mood: 4);
    expect(
      await db.diaryEntriesDao.watchDay('2026-12-08').first,
      isA<DiaryEntry>(),
    );
  });

  test('a version 8 database upgrades to 9, adding exposures', () async {
    final schema = await verifier.schemaAt(8);

    final oldDb = v8.DatabaseAtV8(schema.newConnection());
    await oldDb.customStatement(
      'INSERT INTO thoughts (id, situation, anxious_thought, priority, '
      "created_at, updated_at) VALUES (1, 'Before the exam', 'I will fail', "
      "'high', 1000, 1500)",
    );
    await oldDb.customStatement(
      'INSERT INTO belief_ratings (thought_id, value, created_at) '
      'VALUES (1, 7, 1000)',
    );
    await oldDb.customStatement(
      'INSERT INTO supplement_items (supplement, title, details, created_at, '
      "updated_at) VALUES ('coping_kit', 'Walk', '', 1200, 1200)",
    );
    await oldDb.customStatement(
      'INSERT INTO diary_entries (day, mood, body, created_at, updated_at) '
      "VALUES ('2026-12-08', 4, 'Fine', 1300, 1300)",
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 9);

    expect(await _tableNames(db), contains('exposures'));
    expect(
      (await db.select(db.thoughts).get()).single.situation,
      'Before the exam',
    );
    expect((await db.select(db.beliefRatings).get()).single.value, 7);
    expect((await db.select(db.supplementItems).get()).single.title, 'Walk');
    expect((await db.select(db.diaryEntries).get()).single.body, 'Fine');
    expect(await db.select(db.exposures).get(), isEmpty);
    await db.exposuresDao.saveExposure(
      thoughtId: 1,
      day: '2026-12-08',
      score: 6,
    );
    expect(await db.exposuresDao.findForDay(1, '2026-12-08'), isA<Exposure>());
  });

  test(
    'a version 9 database upgrades to 10, deleting Predict and test records',
    () async {
      final schema = await verifier.schemaAt(9);

      final oldDb = v9.DatabaseAtV9(schema.newConnection());
      await oldDb.customStatement(
        'INSERT INTO thoughts (id, situation, anxious_thought, priority, '
        "created_at, updated_at) VALUES (1, 'Before the exam', 'I will fail', "
        "'high', 1000, 1500)",
      );
      await oldDb.customStatement(
        'INSERT INTO belief_ratings (thought_id, value, created_at) '
        'VALUES (1, 7, 1000)',
      );
      await oldDb.customStatement(
        'INSERT INTO exercise_records (thought_id, exercise, answers, '
        "created_at, updated_at) VALUES (1, 'predict_and_test', '{}', 1100, 1100)",
      );
      await oldDb.customStatement(
        'INSERT INTO exercise_records (thought_id, exercise, answers, '
        "created_at, updated_at) VALUES (1, 'detective', '{}', 1200, 1200)",
      );
      await oldDb.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 10);

      final records = await db.select(db.exerciseRecords).get();
      expect(records.map((r) => r.exercise), ['detective']);
      expect(
        (await db.select(db.thoughts).get()).single.situation,
        'Before the exam',
      );
      expect((await db.select(db.beliefRatings).get()).single.value, 7);
    },
  );

  test('a version 10 database upgrades to 11, adding app_settings', () async {
    final schema = await verifier.schemaAt(10);

    final oldDb = v10.DatabaseAtV10(schema.newConnection());
    await oldDb.customStatement(
      'INSERT INTO thoughts (id, situation, anxious_thought, priority, '
      "created_at, updated_at) VALUES (1, 'Before the exam', 'I will fail', "
      "'high', 1000, 1500)",
    );
    await oldDb.customStatement(
      'INSERT INTO exercise_records (thought_id, exercise, answers, '
      "created_at, updated_at) VALUES (1, 'detective', '{}', 1200, 1200)",
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 11);

    expect(await _tableNames(db), contains('app_settings'));
    expect(
      (await db.select(db.thoughts).get()).single.situation,
      'Before the exam',
    );
    expect(
      (await db.select(db.exerciseRecords).get()).single.exercise,
      'detective',
    );
    expect(await db.select(db.appSettings).get(), isEmpty);
  });

  test('a version 11 database upgrades to 12, adding daily_basics', () async {
    final schema = await verifier.schemaAt(11);

    final oldDb = v11.DatabaseAtV11(schema.newConnection());
    await oldDb.customStatement(
      "INSERT INTO diary_entries (day, mood, body, created_at, updated_at) "
      "VALUES ('2026-12-08', 4, 'Good day', 1000, 1000)",
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);
    await verifier.migrateAndValidate(db, 12);

    expect(await _tableNames(db), contains('daily_basics'));
    expect(
      (await db.select(db.diaryEntries).get()).single.body,
      'Good day',
    );
    expect(await db.select(db.dailyBasics).get(), isEmpty);
  });

  test(
    'a version 12 database upgrades to 13, splitting legacy brace_yourself records',
    () async {
      final schema = await verifier.schemaAt(12);

      final oldDb = v12.DatabaseAtV12(schema.newConnection());
      await oldDb.customStatement(
        'INSERT INTO thoughts (id, situation, anxious_thought, priority, '
        "created_at, updated_at) VALUES "
        "(1, 'Demo', 'Freeze', 'high', 1000, 1000), "
        "(2, 'Party', 'Ignored', 'low', 1000, 1000), "
        "(3, 'Call', 'Blank', 'medium', 1000, 1000)",
      );
      await oldDb.customStatement(
        'INSERT INTO exercise_records (thought_id, exercise, answers, '
        'created_at, updated_at) VALUES '
        "(1, 'brace_yourself', "
        '\'{"action":"Breathe","worst":"Stumble","best":"","likely":"Fine"}\', '
        '1100, 1200), '
        "(2, 'brace_yourself', "
        '\'{"action":"","worst":"Alone","best":"Fun","likely":""}\', '
        '2100, 2200), '
        "(3, 'brace_yourself', "
        '\'{"action":"Ask first","worst":"","best":"","likely":""}\', '
        '3100, 3200)',
      );
      await oldDb.close();

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, 13);

      final records = await (db.select(
        db.exerciseRecords,
      )..orderBy([(r) => OrderingTerm.asc(r.thoughtId)])).get();

      final map = {for (final r in records) (r.thoughtId, r.exercise): r};

      expect(map.keys, {
        (1, 'predict_outcome'),
        (1, 'brace_yourself'),
        (2, 'predict_outcome'),
        (3, 'brace_yourself'),
      });
      expect(jsonDecode(map[(1, 'predict_outcome')]!.answers), {
        'worst': 'Stumble',
        'best': '',
        'likely': 'Fine',
      });
      expect(jsonDecode(map[(1, 'brace_yourself')]!.answers), {
        'action': 'Breathe',
        'solutions': <Object?>[],
      });
      expect(map[(1, 'predict_outcome')]!.createdAt, 1100);
      expect(map[(1, 'predict_outcome')]!.updatedAt, 1200);
      expect(jsonDecode(map[(2, 'predict_outcome')]!.answers), {
        'worst': 'Alone',
        'best': 'Fun',
        'likely': '',
      });
      expect(jsonDecode(map[(3, 'brace_yourself')]!.answers), {
        'action': 'Ask first',
        'solutions': <Object?>[],
      });
    },
  );
}

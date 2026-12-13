import 'dart:convert';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';
import 'package:lumi_cbt/features/supplements/logic/knowing_yourself.dart';

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  decodeTests();
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  final exportedAt = DateTime.utc(2026, 12, 9, 10);

  Future<Map<String, Object?>> exported() async {
    final snapshot = await db.backupDao.readAll();
    return jsonDecode(encodeBackup(snapshot, exportedAt))
        as Map<String, Object?>;
  }

  // DB-007
  test(
    'the file has the marker, the version, the time and three lists',
    () async {
      final file = await exported();

      expect(file['app'], 'lumi');
      expect(file['formatVersion'], 1);
      expect(file['exportedAt'], exportedAt.millisecondsSinceEpoch);
      expect(file['thoughts'], isA<List<Object?>>());
      expect(file['beliefRatings'], isA<List<Object?>>());
      expect(file['exerciseRecords'], isA<List<Object?>>());
    },
  );

  // DB-006
  test('nothing recorded still gives a file with empty lists', () async {
    final file = await exported();

    expect(file['thoughts'], isEmpty);
    expect(file['beliefRatings'], isEmpty);
    expect(file['exerciseRecords'], isEmpty);
    expect(file['supplementItems'], isEmpty);
  });

  // DB-007, DB-008
  test('every field is kept and links use the thought id', () async {
    final id = await db.thoughtsDao.createThought(
      priority: ThoughtPriority.high,
      situation: 'At school',
      anxiousThought: 'I will fail',
      rating: 7,
      now: 1000,
    );
    await db.thoughtsDao.addRating(thoughtId: id, value: 4, now: 2000);
    const answers = '{"statement":"Some people like me","trueClues":["a"]}';
    await db.exerciseRecordsDao.saveRecord(
      thoughtId: id,
      exercise: 'detective',
      answers: answers,
    );

    final file = await exported();

    final thought =
        (file['thoughts']! as List<Object?>).single! as Map<String, Object?>;
    expect(thought['id'], id);
    expect(thought['situation'], 'At school');
    expect(thought['anxiousThought'], 'I will fail');
    expect(thought['priority'], 'high');
    expect(thought.keys, containsAll(['createdAt', 'updatedAt']));
    expect(thought.containsKey('happenedAt'), isFalse);
    final ratings = (file['beliefRatings']! as List<Object?>)
        .cast<Map<String, Object?>>();
    expect(ratings.map((r) => r['thoughtId']), [id, id]);
    expect(ratings.map((r) => r['value']), [7, 4]);
    final record =
        (file['exerciseRecords']! as List<Object?>).single!
            as Map<String, Object?>;
    expect(record['thoughtId'], id);
    expect(record['exercise'], 'detective');
    expect(record['answers'], answers);
  });

  // DB-005
  test('a thought without priority is written with null', () async {
    final id = await db.thoughtsDao.createThought(
      priority: ThoughtPriority.low,
      situation: 's',
      anxiousThought: 't',
      rating: 1,
      now: 1,
    );
    await (db.update(db.thoughts)..where((t) => t.id.equals(id))).write(
      const ThoughtsCompanion(priority: Value(null)),
    );

    final file = await exported();

    expect(
      ((file['thoughts']! as List<Object?>).single!
          as Map<String, Object?>)['priority'],
      isNull,
    );
  });
}

Map<String, Object?> _goodFile() => {
  'app': 'lumi',
  'formatVersion': 1,
  'exportedAt': 5,
  'thoughts': [
    {
      'id': 1,
      'situation': 's',
      'anxiousThought': 't',
      'priority': 'high',
      'createdAt': 10,
      'updatedAt': 10,
    },
  ],
  'beliefRatings': [
    {'id': 1, 'thoughtId': 1, 'value': 7, 'createdAt': 10},
  ],
  'exerciseRecords': [
    {
      'id': 1,
      'thoughtId': 1,
      'exercise': 'detective',
      'answers': '{"statement":"x"}',
      'createdAt': 10,
      'updatedAt': 10,
    },
  ],
};

BackupProblem? _problemOf(String text) {
  try {
    decodeBackup(text);
    return null;
  } on BackupFormatException catch (e) {
    return e.problem;
  }
}

BackupProblem? _problemWith(void Function(Map<String, Object?> file) change) {
  final file = jsonDecode(jsonEncode(_goodFile())) as Map<String, Object?>;
  change(file);
  return _problemOf(jsonEncode(file));
}

Map<String, Object?> _first(Map<String, Object?> file, String list) =>
    ((file[list]! as List<Object?>).first! as Map<String, Object?>);

void decodeTests() {
  group('decodeBackup', () {
    // DB-010
    test('text that is not JSON, or not an object, is not a Lumi file', () {
      expect(_problemOf('hello'), BackupProblem.notLumi);
      expect(_problemOf('[1, 2]'), BackupProblem.notLumi);
      expect(_problemOf(''), BackupProblem.notLumi);
    });

    // DB-011
    test('JSON without the lumi marker is not a Lumi file', () {
      expect(_problemOf('{"thoughts": []}'), BackupProblem.notLumi);
      expect(_problemWith((f) => f['app'] = 'other'), BackupProblem.notLumi);
    });

    // DB-012
    test('a newer formatVersion is refused as newer', () {
      expect(
        _problemWith((f) => f['formatVersion'] = 2),
        BackupProblem.newerVersion,
      );
    });

    // DB-013
    test('missing or wrongly typed data is damaged', () {
      expect(_problemWith((f) => f.remove('thoughts')), BackupProblem.damaged);
      expect(
        _problemWith((f) => f['formatVersion'] = 'one'),
        BackupProblem.damaged,
      );
      expect(
        _problemWith((f) => _first(f, 'thoughts').remove('situation')),
        BackupProblem.damaged,
      );
      expect(
        _problemWith((f) => _first(f, 'thoughts')['createdAt'] = 'x'),
        BackupProblem.damaged,
      );
      expect(
        _problemWith((f) => _first(f, 'thoughts')['priority'] = 'urgent'),
        BackupProblem.damaged,
      );
    });

    // DB-013
    test('a rating outside 0 to 10 is damaged', () {
      expect(
        _problemWith((f) => _first(f, 'beliefRatings')['value'] = 11),
        BackupProblem.damaged,
      );
      expect(
        _problemWith((f) => _first(f, 'beliefRatings')['value'] = -1),
        BackupProblem.damaged,
      );
    });

    // DB-013
    test(
      'a rating or record of a thought that is not in the file is damaged',
      () {
        expect(
          _problemWith((f) => _first(f, 'beliefRatings')['thoughtId'] = 9),
          BackupProblem.damaged,
        );
        expect(
          _problemWith((f) => _first(f, 'exerciseRecords')['thoughtId'] = 9),
          BackupProblem.damaged,
        );
      },
    );

    // DB-013
    test('duplicate ids, or two records of one exercise, are damaged', () {
      expect(
        _problemWith((f) {
          final list = f['thoughts']! as List<Object?>;
          list.add(Map<String, Object?>.of(_first(f, 'thoughts')));
        }),
        BackupProblem.damaged,
      );
      expect(
        _problemWith((f) {
          final list = f['exerciseRecords']! as List<Object?>;
          list.add({..._first(f, 'exerciseRecords'), 'id': 2});
        }),
        BackupProblem.damaged,
      );
    });

    // DB-009
    test('a good file decodes, a missing priority staying null', () {
      final snapshot = decodeBackup(jsonEncode(_goodFile()));
      expect(snapshot.thoughts.single.priority, ThoughtPriority.high);
      expect(snapshot.beliefRatings.single.value, 7);
      expect(snapshot.exerciseRecords.single.answers, '{"statement":"x"}');

      final noPriority = decodeBackup(
        jsonEncode(
          (jsonDecode(jsonEncode(_goodFile())) as Map<String, Object?>)
            ..['thoughts'] = [
              {..._first(_goodFile(), 'thoughts'), 'priority': null},
            ],
        ),
      );
      expect(noPriority.thoughts.single.priority, isNull);
    });

    // DB-025
    test('unknown fields on thoughts, ratings and records are ignored', () {
      final plain = decodeBackup(jsonEncode(_goodFile()));
      final withExtras =
          jsonDecode(jsonEncode(_goodFile())) as Map<String, Object?>;
      for (final key in ['thoughts', 'beliefRatings', 'exerciseRecords']) {
        for (final row in withExtras[key]! as List<Object?>) {
          (row! as Map<String, Object?>)['futureField'] = {'any': 'thing'};
        }
      }
      withExtras['topLevelExtra'] = true;

      final decoded = decodeBackup(jsonEncode(withExtras));

      expect(decoded.thoughts, plain.thoughts);
      expect(decoded.beliefRatings, plain.beliefRatings);
      expect(decoded.exerciseRecords, plain.exerciseRecords);
    });

    // DB-026
    test('an older file that still has happenedAt decodes without it', () {
      final old = jsonDecode(jsonEncode(_goodFile())) as Map<String, Object?>;
      (_first(old, 'thoughts'))['happenedAt'] = 400;

      final decoded = decodeBackup(jsonEncode(old));

      expect(decoded.thoughts.single.createdAt, 10);
      expect(decoded.thoughts.single.situation, 's');
    });

    // DB-027
    test('a file with no supplementItems list decodes with none', () {
      final decoded = decodeBackup(jsonEncode(_goodFile()));

      expect(decoded.supplementItems, isEmpty);
    });

    group('coping methods', () {
      Map<String, Object?> withItems(List<Map<String, Object?>> items) {
        final file =
            jsonDecode(jsonEncode(_goodFile())) as Map<String, Object?>;
        file['supplementItems'] = items;
        return file;
      }

      Map<String, Object?> item({
        Object? id = 1,
        Object? supplement = 'coping_kit',
        Object? title = 'Box breathing',
        Object? details = 'In four, hold four',
      }) => {
        'id': id,
        'supplement': supplement,
        'title': title,
        'details': details,
        'createdAt': 20,
        'updatedAt': 30,
      };

      test('a good list decodes with every field', () {
        final decoded = decodeBackup(jsonEncode(withItems([item()])));

        final i = decoded.supplementItems.single;
        expect(i.supplement, 'coping_kit');
        expect(i.title, 'Box breathing');
        expect(i.details, 'In four, hold four');
        expect(i.createdAt, 20);
        expect(i.updatedAt, 30);
      });

      // DB-028
      test('missing details default to empty text', () {
        final row = item()..remove('details');

        final decoded = decodeBackup(jsonEncode(withItems([row])));

        expect(decoded.supplementItems.single.details, '');
      });

      // DB-029
      test('a missing name, a wrong type or a repeated id is damaged', () {
        BackupProblem? problem(List<Map<String, Object?>> items) =>
            _problemOf(jsonEncode(withItems(items)));

        expect(problem([item()..remove('title')]), BackupProblem.damaged);
        expect(problem([item(title: 5)]), BackupProblem.damaged);
        expect(problem([item(details: 5)]), BackupProblem.damaged);
        expect(problem([item(id: 'one')]), BackupProblem.damaged);
        expect(problem([item(), item()]), BackupProblem.damaged);
        expect(
          _problemOf(
            jsonEncode((withItems([item()]))..['supplementItems'] = 'oops'),
          ),
          BackupProblem.damaged,
        );
      });

      // DB-031
      test('an item of an unknown supplement is kept', () {
        final decoded = decodeBackup(
          jsonEncode(withItems([item(supplement: 'future_supplement')])),
        );

        expect(decoded.supplementItems.single.supplement, 'future_supplement');
      });
    });

    // DB-009
    test('what is exported decodes to the same rows', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final id = await db.thoughtsDao.createThought(
        priority: ThoughtPriority.low,
        situation: 'a',
        anxiousThought: 'b',
        rating: 5,
        now: 100,
      );
      await db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: '{"statement":"x"}',
      );
      await db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'Box breathing',
        details: 'In four, hold four',
        now: 500,
      );
      await db.supplementItemsDao.replaceEntries('things_i_like', [
        (title: 'Kind', details: 'good'),
        (title: 'Quiet', details: 'neutral'),
        (title: 'Overthinks', details: 'bad'),
      ], now: 600);
      final snapshot = await db.backupDao.readAll();

      final back = decodeBackup(encodeBackup(snapshot, DateTime(2026)));

      expect(back.thoughts, snapshot.thoughts);
      expect(back.beliefRatings, snapshot.beliefRatings);
      expect(back.exerciseRecords, snapshot.exerciseRecords);
      expect(back.supplementItems, snapshot.supplementItems);
      expect(back.supplementItems, hasLength(4));
      // DB-032: the entries come back under their categories in written order.
      final entries = groupKnowingYourselfItems([
        for (final i in back.supplementItems)
          if (i.supplement == 'things_i_like') i,
      ]);
      expect(entries.good, ['Kind']);
      expect(entries.neutral, ['Quiet']);
      expect(entries.bad, ['Overthinks']);

      // And after a wipe and an import, Knowing yourself lists them in order.
      await db.backupDao.deleteAll();
      await db.backupDao.replaceAll(back);
      final restored = await db.supplementItemsDao
          .watchItems('things_i_like', newestFirst: false)
          .first;
      final restoredEntries = groupKnowingYourselfItems(restored);
      expect(restoredEntries.good, ['Kind']);
      expect(restoredEntries.neutral, ['Quiet']);
      expect(restoredEntries.bad, ['Overthinks']);
    });

    // DB-076
    test('legacy uncategorized things_i_like backup items default to Good', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.supplementItemsDao.replaceItems('things_i_like', [
        'Kind',
        'Patient',
      ], now: 600);
      final snapshot = await db.backupDao.readAll();
      final back = decodeBackup(encodeBackup(snapshot, DateTime(2026)));
      await db.backupDao.deleteAll();
      await db.backupDao.replaceAll(back);
      final restored = await db.supplementItemsDao
          .watchItems('things_i_like', newestFirst: false)
          .first;
      final entries = groupKnowingYourselfItems(restored);
      expect(entries.good, ['Kind', 'Patient']);
      expect(entries.neutral, isEmpty);
      expect(entries.bad, isEmpty);
    });

    group('legacy brace_yourself split', () {
      Map<String, Object?> withBrace(String answers) {
        final file =
            jsonDecode(jsonEncode(_goodFile())) as Map<String, Object?>;
        file['exerciseRecords'] = [
          {
            'id': 1,
            'thoughtId': 1,
            'exercise': 'brace_yourself',
            'answers': answers,
            'createdAt': 10,
            'updatedAt': 20,
          },
        ];
        return file;
      }

      // DB-066
      test('legacy record with both action and outcomes splits into two', () {
        final decoded = decodeBackup(
          jsonEncode(
            withBrace(
              jsonEncode({
                'action': 'Breathe',
                'worst': 'Freeze',
                'best': '',
                'likely': 'Fine',
              }),
            ),
          ),
        );

        final byExercise = {
          for (final r in decoded.exerciseRecords) r.exercise: r,
        };
        expect(byExercise.keys, {'predict_outcome', 'brace_yourself'});
        expect(
          {for (final r in decoded.exerciseRecords) r.id}.length,
          2,
        );
        expect(jsonDecode(byExercise['predict_outcome']!.answers), {
          'worst': 'Freeze',
          'best': '',
          'likely': 'Fine',
        });
        expect(jsonDecode(byExercise['brace_yourself']!.answers), {
          'action': 'Breathe',
          'solutions': <Object?>[],
        });
      });

      // DB-067
      test('legacy record with outcomes only creates predict_outcome only', () {
        final decoded = decodeBackup(
          jsonEncode(
            withBrace(
              jsonEncode({
                'action': '',
                'worst': 'Freeze',
                'best': '',
                'likely': '',
              }),
            ),
          ),
        );

        expect(decoded.exerciseRecords, hasLength(1));
        expect(decoded.exerciseRecords.single.exercise, 'predict_outcome');
        expect(jsonDecode(decoded.exerciseRecords.single.answers), {
          'worst': 'Freeze',
          'best': '',
          'likely': '',
        });
      });

      // DB-068
      test('legacy record with action only keeps brace_yourself only', () {
        final decoded = decodeBackup(
          jsonEncode(
            withBrace(
              jsonEncode({
                'action': 'Breathe',
                'worst': '',
                'best': '',
                'likely': '',
              }),
            ),
          ),
        );

        expect(decoded.exerciseRecords, hasLength(1));
        expect(decoded.exerciseRecords.single.exercise, 'brace_yourself');
        expect(jsonDecode(decoded.exerciseRecords.single.answers), {
          'action': 'Breathe',
          'solutions': <Object?>[],
        });
      });
    });

    group('exposureComparisons', () {
      Map<String, Object?> baseWithComparison(
        List<Map<String, Object?>> comparisons,
      ) => {
        'app': 'lumi',
        'formatVersion': 1,
        'exportedAt': 1000,
        'thoughts': [
          {
            'id': 1,
            'situation': 'Stand-up',
            'anxiousThought': 'Freeze',
            'priority': 'high',
            'createdAt': 10,
            'updatedAt': 10,
          },
        ],
        'beliefRatings': [
          {'id': 1, 'thoughtId': 1, 'value': 7, 'createdAt': 10},
        ],
        'exerciseRecords': <Object?>[],
        'exposures': [
          {
            'id': 10,
            'thoughtId': 1,
            'day': '2026-12-08',
            'score': 8,
            'note': 'Went fine',
            'createdAt': 20,
            'updatedAt': 20,
          },
        ],
        'exposureComparisons': comparisons,
      };

      // DB-007, DB-069
      test('encodes and decodes exposureComparisons round trip', () {
        final snapshot = DatabaseSnapshot(
          thoughts: [
            Thought(
              id: 1,
              situation: 'Stand-up',
              anxiousThought: 'Freeze',
              priority: ThoughtPriority.high,
              createdAt: 10,
              updatedAt: 10,
            ),
          ],
          beliefRatings: [
            BeliefRating(id: 1, thoughtId: 1, value: 7, createdAt: 10),
          ],
          exerciseRecords: const [],
          exposures: [
            Exposure(
              id: 10,
              thoughtId: 1,
              day: '2026-12-08',
              score: 8,
              note: 'Went fine',
              createdAt: 20,
              updatedAt: 20,
            ),
          ],
          exposureComparisons: [
            ExposureComparison(
              id: 3,
              exposureId: 10,
              exercise: 'detective',
              body: 'It went calmer than expected',
              createdAt: 30,
              updatedAt: 40,
            ),
          ],
        );

        final encoded = encodeBackup(snapshot, DateTime.fromMillisecondsSinceEpoch(999));
        final map = jsonDecode(encoded) as Map<String, Object?>;
        expect(map.containsKey('exposureComparisons'), isTrue);

        final decoded = decodeBackup(encoded);
        expect(decoded.exposureComparisons, hasLength(1));
        final c = decoded.exposureComparisons.single;
        expect(c.id, 3);
        expect(c.exposureId, 10);
        expect(c.exercise, 'detective');
        expect(c.body, 'It went calmer than expected');
        expect(c.createdAt, 30);
        expect(c.updatedAt, 40);
      });

      // DB-070
      test('older backup without exposureComparisons imports empty', () {
        final raw = baseWithComparison(const [])..remove('exposureComparisons');
        final decoded = decodeBackup(jsonEncode(raw));
        expect(decoded.exposureComparisons, isEmpty);
      });

      // DB-071
      test('unknown exposureId is rejected as damaged', () {
        final raw = baseWithComparison([
          {
            'id': 1,
            'exposureId': 999,
            'exercise': 'detective',
            'text': 'Held up',
            'createdAt': 30,
            'updatedAt': 30,
          },
        ]);
        expect(
          () => decodeBackup(jsonEncode(raw)),
          throwsA(
            isA<BackupFormatException>().having(
              (e) => e.problem,
              'problem',
              BackupProblem.damaged,
            ),
          ),
        );
      });

      // DB-072
      test('duplicate id or duplicate (exposureId, exercise) is rejected', () {
        final dupId = baseWithComparison([
          {
            'id': 1,
            'exposureId': 10,
            'exercise': 'detective',
            'text': 'A',
            'createdAt': 30,
            'updatedAt': 30,
          },
          {
            'id': 1,
            'exposureId': 10,
            'exercise': 'control_check',
            'text': 'B',
            'createdAt': 30,
            'updatedAt': 30,
          },
        ]);
        expect(
          () => decodeBackup(jsonEncode(dupId)),
          throwsA(isA<BackupFormatException>()),
        );

        final dupPair = baseWithComparison([
          {
            'id': 1,
            'exposureId': 10,
            'exercise': 'detective',
            'text': 'A',
            'createdAt': 30,
            'updatedAt': 30,
          },
          {
            'id': 2,
            'exposureId': 10,
            'exercise': 'detective',
            'text': 'B',
            'createdAt': 30,
            'updatedAt': 30,
          },
        ]);
        expect(
          () => decodeBackup(jsonEncode(dupPair)),
          throwsA(isA<BackupFormatException>()),
        );
      });

      // DB-073
      test('missing or empty text or mistyped exposureId is rejected', () {
        final emptyText = baseWithComparison([
          {
            'id': 1,
            'exposureId': 10,
            'exercise': 'detective',
            'text': '   ',
            'createdAt': 30,
            'updatedAt': 30,
          },
        ]);
        expect(
          () => decodeBackup(jsonEncode(emptyText)),
          throwsA(isA<BackupFormatException>()),
        );

        final badExposureId = baseWithComparison([
          {
            'id': 1,
            'exposureId': '10',
            'exercise': 'detective',
            'text': 'Held up',
            'createdAt': 30,
            'updatedAt': 30,
          },
        ]);
        expect(
          () => decodeBackup(jsonEncode(badExposureId)),
          throwsA(isA<BackupFormatException>()),
        );
      });

      // DB-074
      test('retired exercise comparison is dropped on import', () {
        final raw = baseWithComparison([
          {
            'id': 1,
            'exposureId': 10,
            'exercise': 'predict_and_test',
            'text': 'Old retired',
            'createdAt': 30,
            'updatedAt': 30,
          },
          {
            'id': 2,
            'exposureId': 10,
            'exercise': 'detective',
            'text': 'Still active',
            'createdAt': 30,
            'updatedAt': 30,
          },
        ]);
        final decoded = decodeBackup(jsonEncode(raw));
        expect(decoded.exposureComparisons, hasLength(1));
        expect(decoded.exposureComparisons.single.exercise, 'detective');
      });

      // DB-075
      test('unknown extra field on comparison is ignored', () {
        final raw = baseWithComparison([
          {
            'id': 1,
            'exposureId': 10,
            'exercise': 'detective',
            'text': 'Held up',
            'createdAt': 30,
            'updatedAt': 30,
            'extraField': 'ignored',
          },
        ]);
        final decoded = decodeBackup(jsonEncode(raw));
        expect(decoded.exposureComparisons.single.body, 'Held up');
      });
    });
  });
}

import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';

const Object _absent = Object();

/// A file with one thought (id 1) and, unless [exposures] is [_absent], that
/// exposures list.
Map<String, Object?> _file({Object? exposures = _absent}) => {
  'app': 'lumi',
  'formatVersion': 1,
  'exportedAt': 5,
  'thoughts': [
    {
      'id': 1,
      'situation': 's',
      'anxiousThought': 't',
      'priority': 'low',
      'createdAt': 10,
      'updatedAt': 10,
    },
  ],
  'beliefRatings': <Object?>[],
  'exerciseRecords': <Object?>[],
  if (exposures != _absent) 'exposures': exposures,
};

Map<String, Object?> _exposure({
  Object? id = 1,
  Object? thoughtId = 1,
  Object? day = '2026-12-08',
  Object? score = 9,
  Object? note = 'I aced it',
}) => {
  'id': id,
  'thoughtId': thoughtId,
  'day': day,
  'score': score,
  'note': note,
  'createdAt': 20,
  'updatedAt': 30,
};

BackupProblem? _problem(Map<String, Object?> file) {
  try {
    decodeBackup(jsonEncode(file));
  } on BackupFormatException catch (e) {
    return e.problem;
  }
  return null;
}

void main() {
  // DB-007
  test('the file carries an exposures list with the other lists', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final file = jsonDecode(
      encodeBackup(await db.backupDao.readAll(), DateTime(2026)),
    ) as Map<String, Object?>;

    expect(
      file.keys,
      containsAll([
        'thoughts',
        'beliefRatings',
        'exerciseRecords',
        'supplementItems',
        'diaryEntries',
        'exposures',
      ]),
    );
    expect(file['exposures'], isEmpty);
  });

  // DB-042
  test(
    'exposures round trip with thought, day, score, note and times',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final id = await db.thoughtsDao.createThought(
        priority: ThoughtPriority.low,
        situation: 'a',
        anxiousThought: 'b',
        rating: 5,
        now: 100,
      );
      await db.exposuresDao.saveExposure(
        thoughtId: id,
        day: '2026-12-08',
        score: 9,
        note: 'I aced it',
        now: 200,
      );
      await db.exposuresDao.saveExposure(
        thoughtId: id,
        day: '2026-12-05',
        score: 4,
        now: 300,
      );
      final snapshot = await db.backupDao.readAll();

      final back = decodeBackup(encodeBackup(snapshot, DateTime(2026)));

      expect(back.exposures, snapshot.exposures);
      expect(back.exposures.map((e) => (e.thoughtId, e.day, e.score, e.note)), [
        (id, '2026-12-08', 9, 'I aced it'),
        (id, '2026-12-05', 4, ''),
      ]);
    },
  );

  // DB-044
  test('a file made before exposures decodes with none', () {
    expect(decodeBackup(jsonEncode(_file())).exposures, isEmpty);
    expect(decodeBackup(jsonEncode(_file(exposures: null))).exposures, isEmpty);
  });

  // DB-045
  test('an exposure with no note imports with an empty note', () {
    final row = _exposure()..remove('note');

    final decoded = decodeBackup(jsonEncode(_file(exposures: [row])));

    expect(decoded.exposures.single.note, '');
  });

  // DB-046
  test('a score outside 0 to 10 is damaged', () {
    for (final score in [11, -1, 100]) {
      expect(
        _problem(_file(exposures: [_exposure(score: score)])),
        BackupProblem.damaged,
      );
    }
    expect(_problem(_file(exposures: [_exposure(score: 0)])), isNull);
    expect(_problem(_file(exposures: [_exposure(score: 10)])), isNull);
  });

  // DB-047
  test('an exposure of a thought that is not in the file is damaged', () {
    expect(
      _problem(_file(exposures: [_exposure(thoughtId: 99)])),
      BackupProblem.damaged,
    );
  });

  // DB-048
  test('a day that is not a real YYYY-MM-DD date is damaged', () {
    for (final day in ['2026-02-30', 'December 8', '2026-1-8', '']) {
      expect(
        _problem(_file(exposures: [_exposure(day: day)])),
        BackupProblem.damaged,
      );
    }
  });

  // DB-049
  test('a repeated id, or a repeated thought and day, is damaged', () {
    expect(
      _problem(
        _file(
          exposures: [
            _exposure(),
            _exposure(day: '2026-12-09'),
          ],
        ),
      ),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(exposures: [_exposure(), _exposure(id: 2)])),
      BackupProblem.damaged,
    );
    expect(
      _problem(
        _file(
          exposures: [
            _exposure(),
            _exposure(id: 2, day: '2026-12-09'),
          ],
        ),
      ),
      isNull,
    );
  });

  // DB-050
  test('a missing or mistyped field is damaged', () {
    expect(
      _problem(_file(exposures: [_exposure()..remove('id')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(exposures: [_exposure()..remove('thoughtId')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(exposures: [_exposure(score: 'great')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(exposures: [_exposure(note: 5)])),
      BackupProblem.damaged,
    );
    expect(_problem(_file(exposures: 'oops')), BackupProblem.damaged);
  });

  // DB-051
  test('an extra field on an exposure is ignored', () {
    final plain = decodeBackup(jsonEncode(_file(exposures: [_exposure()])));
    final extra = decodeBackup(
      jsonEncode(_file(exposures: [_exposure()..['futureField'] = 'x'])),
    );

    expect(extra.exposures, plain.exposures);
  });
}

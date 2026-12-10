import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';

Map<String, Object?> _record(int id, String exercise) => {
  'id': id,
  'thoughtId': 1,
  'exercise': exercise,
  'answers': '{}',
  'createdAt': 10,
  'updatedAt': 10,
};

/// A backup made before Predict and test was removed: one thought with the
/// given exercise records.
String _oldBackup(List<Map<String, Object?>> records) => jsonEncode({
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
  'beliefRatings': [
    {'id': 1, 'thoughtId': 1, 'value': 7, 'createdAt': 10},
  ],
  'exerciseRecords': records,
});

void main() {
  // DB-052
  test('a backup with a Predict and test record imports without it', () async {
    final snapshot = decodeBackup(
      _oldBackup([_record(1, 'predict_and_test'), _record(2, 'detective')]),
    );
    expect(snapshot.exerciseRecords.map((r) => r.exercise), ['detective']);

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.backupDao.replaceAll(snapshot);

    final stored = await db.select(db.exerciseRecords).get();
    expect(stored.map((r) => r.exercise), ['detective']);
  });

  // DB-053
  test('a new export of such a backup holds no Predict and test', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.backupDao.replaceAll(
      decodeBackup(
        _oldBackup([_record(1, 'predict_and_test'), _record(2, 'detective')]),
      ),
    );

    final text = encodeBackup(await db.backupDao.readAll(), DateTime(2026));

    expect(text, isNot(contains('predict_and_test')));
    expect(text, contains('detective'));
  });

  // DB-054
  test('a thought whose only record was Predict and test still imports', () {
    final snapshot = decodeBackup(_oldBackup([_record(1, 'predict_and_test')]));

    expect(snapshot.exerciseRecords, isEmpty);
    expect(snapshot.thoughts.single.anxiousThought, 't');
    expect(snapshot.beliefRatings.single.value, 7);
  });
}

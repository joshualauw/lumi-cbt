import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';

Map<String, Object?> _file({Object? diary = _absent}) => {
  'app': 'lumi',
  'formatVersion': 1,
  'exportedAt': 5,
  'thoughts': <Object?>[],
  'beliefRatings': <Object?>[],
  'exerciseRecords': <Object?>[],
  if (diary != _absent) 'diaryEntries': diary,
};

const Object _absent = Object();

Map<String, Object?> _entry({
  Object? id = 1,
  Object? day = '2026-12-08',
  Object? mood = 4,
  Object? text = 'Exam went well',
}) => {
  'id': id,
  'day': day,
  'mood': mood,
  'text': text,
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
  test(
    'the file carries a diaryEntries list next to the other lists',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final file = jsonDecode(
        encodeBackup(await db.backupDao.readAll(), DateTime(2026)),
      ) as Map<String, Object?>;

      expect(file['diaryEntries'], isA<List<Object?>>());
      expect(
        file.keys,
        containsAll([
          'thoughts',
          'beliefRatings',
          'exerciseRecords',
          'supplementItems',
          'diaryEntries',
        ]),
      );
    },
  );

  // DB-033
  test('entries round trip with their mood, text, day and times', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.diaryEntriesDao.saveEntry(
      day: '2026-12-08',
      mood: 4,
      text: 'Exam went well',
      now: 100,
    );
    await db.diaryEntriesDao.saveEntry(day: '2026-12-09', mood: 1, now: 200);
    final snapshot = await db.backupDao.readAll();

    final back = decodeBackup(encodeBackup(snapshot, DateTime(2026)));

    expect(back.diaryEntries, snapshot.diaryEntries);
    expect(back.diaryEntries.map((e) => (e.day, e.mood, e.body)), [
      ('2026-12-08', 4, 'Exam went well'),
      ('2026-12-09', 1, ''),
    ]);
  });

  // DB-035
  test('a file made before the diary decodes with no entries', () {
    expect(decodeBackup(jsonEncode(_file())).diaryEntries, isEmpty);
    expect(decodeBackup(jsonEncode(_file(diary: null))).diaryEntries, isEmpty);
  });

  // DB-036
  test('an entry with no text imports with empty text', () {
    final entry = _entry()..remove('text');

    final decoded = decodeBackup(jsonEncode(_file(diary: [entry])));

    expect(decoded.diaryEntries.single.body, '');
  });

  // DB-037
  test('a mood outside 0 to 5 is damaged', () {
    for (final mood in [6, -1, 100]) {
      expect(
        _problem(_file(diary: [_entry(mood: mood)])),
        BackupProblem.damaged,
      );
    }
    expect(_problem(_file(diary: [_entry(mood: 0)])), isNull);
    expect(_problem(_file(diary: [_entry(mood: 5)])), isNull);
  });

  // DB-038
  test('a day that is not a real YYYY-MM-DD date is damaged', () {
    for (final day in [
      '2026-02-30',
      'December 8',
      '2026-1-8',
      '',
      '2026-13-01',
    ]) {
      expect(_problem(_file(diary: [_entry(day: day)])), BackupProblem.damaged);
    }
    expect(_problem(_file(diary: [_entry(day: '2028-02-29')])), isNull);
  });

  // DB-039
  test('a day used twice, or an id used twice, is damaged', () {
    expect(
      _problem(_file(diary: [_entry(), _entry(id: 2)])),
      BackupProblem.damaged,
    );
    expect(
      _problem(
        _file(
          diary: [
            _entry(),
            _entry(day: '2026-12-09'),
          ],
        ),
      ),
      BackupProblem.damaged,
    );
  });

  // DB-040
  test('a missing or mistyped field is damaged', () {
    expect(
      _problem(_file(diary: [_entry()..remove('id')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(diary: [_entry()..remove('day')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(diary: [_entry(mood: 'good')])),
      BackupProblem.damaged,
    );
    expect(_problem(_file(diary: [_entry(text: 5)])), BackupProblem.damaged);
    expect(_problem(_file(diary: 'oops')), BackupProblem.damaged);
    expect(
      _problem(_file(diary: [_entry()..remove('createdAt')])),
      BackupProblem.damaged,
    );
  });

  // DB-041
  test('an extra field on an entry is ignored', () {
    final plain = decodeBackup(jsonEncode(_file(diary: [_entry()])));
    final extra = decodeBackup(
      jsonEncode(_file(diary: [_entry()..['futureField'] = 'x'])),
    );

    expect(extra.diaryEntries, plain.diaryEntries);
  });
}

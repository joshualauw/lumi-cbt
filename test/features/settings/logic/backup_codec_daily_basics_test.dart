import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';

Map<String, Object?> _file({Object? dailyBasics = _absent}) => {
  'app': 'lumi',
  'formatVersion': 1,
  'exportedAt': 5,
  'thoughts': <Object?>[],
  'beliefRatings': <Object?>[],
  'exerciseRecords': <Object?>[],
  if (dailyBasics != _absent) 'dailyBasics': dailyBasics,
};

const Object _absent = Object();

Map<String, Object?> _item({
  Object? id = 1,
  Object? day = '2026-12-08',
  Object? sleepHours = 7.5,
  Object? sleepNote = 'Slept well',
  Object? movement = 'active',
  Object? movementNote = 'Badminton',
  Object? eating = 'good',
  Object? eatingNote = 'Cooked dinner',
}) => {
  'id': id,
  'day': day,
  'sleepHours': sleepHours,
  'sleepNote': sleepNote,
  'movement': movement,
  'movementNote': movementNote,
  'eating': eating,
  'eatingNote': eatingNote,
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
    'the file carries a dailyBasics list next to the other six lists',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final file =
          jsonDecode(
                encodeBackup(await db.backupDao.readAll(), DateTime(2026)),
              )
              as Map<String, Object?>;

      expect(file['dailyBasics'], isA<List<Object?>>());
      expect(
        file.keys,
        containsAll([
          'thoughts',
          'beliefRatings',
          'exerciseRecords',
          'supplementItems',
          'diaryEntries',
          'exposures',
          'dailyBasics',
        ]),
      );
    },
  );

  // DB-057, DB-058
  test('daily basics round trip and replaceAll replaces them', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.dailyBasicsDao.saveForDay(
      day: '2026-12-08',
      sleepHours: 7.5,
      sleepNote: 'Tournament late',
      movement: 'active',
      movementNote: 'Badminton',
      eating: 'good',
      eatingNote: 'Balanced',
      now: 100,
    );
    await db.dailyBasicsDao.saveForDay(
      day: '2026-12-09',
      sleepHours: 6.0,
      now: 200,
    );
    final snapshot = await db.backupDao.readAll();

    final encoded = encodeBackup(snapshot, DateTime(2026));
    await db.backupDao.deleteAll();
    expect((await db.backupDao.readAll()).dailyBasics, isEmpty);

    await db.backupDao.replaceAll(decodeBackup(encoded));
    final restored = (await db.backupDao.readAll()).dailyBasics;

    expect(restored, snapshot.dailyBasics);

    // Replace with a different day (DB-058).
    final other = decodeBackup(
      jsonEncode(_file(dailyBasics: [_item(id: 9, day: '2026-12-03')])),
    );
    await db.backupDao.replaceAll(other);
    final afterReplace = (await db.backupDao.readAll()).dailyBasics;
    expect(afterReplace.map((b) => b.day), ['2026-12-03']);
  });

  // DB-059
  test('a file made before daily basics decodes with empty list', () {
    expect(decodeBackup(jsonEncode(_file())).dailyBasics, isEmpty);
    expect(
      decodeBackup(jsonEncode(_file(dailyBasics: null))).dailyBasics,
      isEmpty,
    );
  });

  // DB-060
  test('omitted optional fields default to null or empty', () {
    final minimal = <String, Object?>{
      'id': 1,
      'day': '2026-12-08',
      'sleepHours': 7,
      'createdAt': 20,
      'updatedAt': 30,
    };

    final decoded = decodeBackup(jsonEncode(_file(dailyBasics: [minimal])));
    final b = decoded.dailyBasics.single;

    expect(b.sleepHours, 7.0);
    expect(b.sleepStart, isNull);
    expect(b.sleepEnd, isNull);
    expect(b.sleepNote, '');
    expect(b.movement, isNull);
    expect(b.movementNote, '');
    expect(b.eating, isNull);
    expect(b.eatingNote, '');
  });

  // DB-061, DB-077
  test('sleep hours <= 0 or > 24 is damaged; non-half-hour and sleepStart/sleepEnd round trip', () {
    for (final hours in [0.0, -1.0, 24.5, 25.0]) {
      expect(
        _problem(_file(dailyBasics: [_item(sleepHours: hours)])),
        BackupProblem.damaged,
      );
    }
    expect(_problem(_file(dailyBasics: [_item(sleepHours: 0.5)])), isNull);
    expect(_problem(_file(dailyBasics: [_item(sleepHours: 7.33)])), isNull);
    expect(_problem(_file(dailyBasics: [_item(sleepHours: 24.0)])), isNull);
    expect(_problem(_file(dailyBasics: [_item(sleepHours: null)])), isNull);

    final withTimes = <String, Object?>{
      ..._item(sleepHours: 7.33),
      'sleepStart': 1000,
      'sleepEnd': 2000,
    };
    final decoded = decodeBackup(jsonEncode(_file(dailyBasics: [withTimes])));
    expect(decoded.dailyBasics.single.sleepStart, 1000);
    expect(decoded.dailyBasics.single.sleepEnd, 2000);

    final badTimes = <String, Object?>{
      ..._item(sleepHours: 7.33),
      'sleepStart': 2000,
      'sleepEnd': 1000,
    };
    expect(
      _problem(_file(dailyBasics: [badTimes])),
      BackupProblem.damaged,
    );
  });

  // DB-062
  test('invalid movement or eating is damaged', () {
    expect(
      _problem(_file(dailyBasics: [_item(movement: 'intense')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(dailyBasics: [_item(eating: 'great')])),
      BackupProblem.damaged,
    );
  });

  // DB-063
  test('impossible or duplicate day is damaged', () {
    expect(
      _problem(_file(dailyBasics: [_item(day: '2026-02-30')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(
        _file(
          dailyBasics: [
            _item(id: 1, day: '2026-12-08'),
            _item(id: 2, day: '2026-12-08'),
          ],
        ),
      ),
      BackupProblem.damaged,
    );
  });

  // DB-064
  test('missing or mistyped field or duplicate id is damaged', () {
    expect(
      _problem(_file(dailyBasics: [_item()..remove('id')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(_file(dailyBasics: [_item(sleepHours: '7.5')])),
      BackupProblem.damaged,
    );
    expect(
      _problem(
        _file(
          dailyBasics: [
            _item(id: 1, day: '2026-12-08'),
            _item(id: 1, day: '2026-12-09'),
          ],
        ),
      ),
      BackupProblem.damaged,
    );
  });

  // DB-065
  test('unknown fields on daily basics are ignored', () {
    final withExtra = _item()..['extraField'] = 'ignored';
    final decoded = decodeBackup(jsonEncode(_file(dailyBasics: [withExtra])));
    expect(decoded.dailyBasics, hasLength(1));
    expect(decoded.dailyBasics.single.sleepHours, 7.5);
  });
}

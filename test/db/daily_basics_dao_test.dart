import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<List<DailyBasicsLog>> rows() => (db.select(
    db.dailyBasics,
  )..orderBy([(e) => OrderingTerm.asc(e.day)])).get();

  // BA-023
  test('saving a day twice leaves one log with the latest values', () async {
    final dao = db.dailyBasicsDao;
    await dao.saveForDay(
      day: '2026-12-08',
      sleepHours: 7.5,
      sleepNote: 'First',
      movement: 'light',
      eating: 'okay',
    );
    await dao.saveForDay(
      day: '2026-12-08',
      sleepHours: 8.0,
      sleepNote: 'Second',
      movement: 'active',
      eating: 'good',
    );

    final all = await rows();
    expect(all, hasLength(1));
    expect(all.single.sleepHours, 8.0);
    expect(all.single.sleepNote, 'Second');
    expect(all.single.movement, 'active');
    expect(all.single.eating, 'good');
  });

  // BA-024
  test('an edit keeps createdAt and moves updatedAt', () async {
    final dao = db.dailyBasicsDao;
    await dao.saveForDay(day: '2026-12-08', sleepHours: 6.5, now: 1000);
    await dao.saveForDay(day: '2026-12-08', sleepHours: 7.0, now: 2000);

    final log = (await rows()).single;
    expect(log.createdAt, 1000);
    expect(log.updatedAt, 2000);
  });

  // BA-013
  test('spaces-only notes are stored as empty', () async {
    final dao = db.dailyBasicsDao;
    await dao.saveForDay(
      day: '2026-12-08',
      sleepHours: 7.0,
      sleepNote: '   ',
      movementNote: '\t\n ',
      eatingNote: '  ',
    );

    final log = (await rows()).single;
    expect(log.sleepNote, '');
    expect(log.movementNote, '');
    expect(log.eatingNote, '');
  });

  // BA-016
  test('saving with all values unset and notes empty deletes the row', () async {
    final dao = db.dailyBasicsDao;
    await dao.saveForDay(day: '2026-12-08', sleepHours: 7.5, movement: 'light');
    expect(await rows(), hasLength(1));

    await dao.saveForDay(day: '2026-12-08', sleepNote: '   ');
    expect(await rows(), isEmpty);
  });

  test('invalid sleepHours, movement, or eating are refused', () async {
    final dao = db.dailyBasicsDao;

    expect(
      () => dao.saveForDay(day: '2026-12-08', sleepHours: 0.0),
      throwsArgumentError,
    );
    expect(
      () => dao.saveForDay(day: '2026-12-08', sleepHours: -1.0),
      throwsArgumentError,
    );
    expect(
      () => dao.saveForDay(day: '2026-12-08', sleepHours: 24.5),
      throwsArgumentError,
    );
    expect(
      () => dao.saveForDay(
        day: '2026-12-08',
        sleepStart: 2000,
        sleepEnd: 1000,
      ),
      throwsArgumentError,
    );
    expect(
      () => dao.saveForDay(day: '2026-12-08', movement: 'intense'),
      throwsArgumentError,
    );
    expect(
      () => dao.saveForDay(day: '2026-12-08', eating: 'great'),
      throwsArgumentError,
    );
    expect(await rows(), isEmpty);
  });

  test('watchDay streams the log of a day, or null', () async {
    final dao = db.dailyBasicsDao;
    expect(await dao.watchDay('2026-12-08').first, isNull);

    await dao.saveForDay(day: '2026-12-08', movement: 'active');
    expect((await dao.watchDay('2026-12-08').first)?.movement, 'active');

    await dao.deleteForDay('2026-12-08');
    expect(await dao.watchDay('2026-12-08').first, isNull);
  });
}

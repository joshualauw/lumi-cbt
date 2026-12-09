import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<List<DiaryEntry>> rows() => (db.select(
    db.diaryEntries,
  )..orderBy([(e) => OrderingTerm.asc(e.day)])).get();

  // DN-021
  test('saving a day twice leaves one entry with the latest values', () async {
    final dao = db.diaryEntriesDao;
    await dao.saveEntry(day: '2026-12-08', mood: 4, text: 'first');
    await dao.saveEntry(day: '2026-12-08', mood: 1, text: 'second');

    final all = await rows();
    expect(all, hasLength(1));
    expect(all.single.mood, 1);
    expect(all.single.body, 'second');
  });

  // DN-022
  test('the same day number in two months is kept as two entries', () async {
    final dao = db.diaryEntriesDao;
    await dao.saveEntry(day: '2026-11-08', mood: 2);
    await dao.saveEntry(day: '2026-12-08', mood: 3);

    expect((await rows()).map((e) => e.day), ['2026-11-08', '2026-12-08']);
  });

  // DN-024
  test('an edit keeps the created time and moves the updated time', () async {
    final dao = db.diaryEntriesDao;
    await dao.saveEntry(day: '2026-12-08', mood: 4, now: 1000);
    await dao.saveEntry(day: '2026-12-08', mood: 5, now: 2000);

    final entry = (await rows()).single;
    expect(entry.createdAt, 1000);
    expect(entry.updatedAt, 2000);
  });

  test('text is empty when none is given', () async {
    await db.diaryEntriesDao.saveEntry(day: '2026-12-08', mood: 3);

    expect((await rows()).single.body, '');
  });

  test('a mood outside 0 to 5 is refused and nothing is stored', () async {
    final dao = db.diaryEntriesDao;

    expect(
      () => dao.saveEntry(day: '2026-12-08', mood: 6),
      throwsArgumentError,
    );
    expect(
      () => dao.saveEntry(day: '2026-12-08', mood: -1),
      throwsArgumentError,
    );
    expect(await rows(), isEmpty);
  });

  test('watchMonth returns only that month, by day', () async {
    final dao = db.diaryEntriesDao;
    await dao.saveEntry(day: '2026-12-09', mood: 1);
    await dao.saveEntry(day: '2026-11-30', mood: 2);
    await dao.saveEntry(day: '2026-12-01', mood: 3);
    await dao.saveEntry(day: '2027-01-01', mood: 4);

    final december = await dao.watchMonth(2026, 12).first;

    expect(december.map((e) => e.day), ['2026-12-01', '2026-12-09']);
  });

  test('watchDay streams the entry of a day, or null', () async {
    final dao = db.diaryEntriesDao;
    expect(await dao.watchDay('2026-12-08').first, isNull);

    await dao.saveEntry(day: '2026-12-08', mood: 4, text: 'hi');

    expect((await dao.watchDay('2026-12-08').first)?.body, 'hi');
  });

  // DN-029
  test(
    'a deleted entry leaves no row and the day can be saved again',
    () async {
      final dao = db.diaryEntriesDao;
      await dao.saveEntry(day: '2026-12-08', mood: 4, text: 'private');

      await dao.deleteEntry('2026-12-08');
      expect(await rows(), isEmpty);

      await dao.saveEntry(day: '2026-12-08', mood: 2);
      expect((await rows()).single.body, '');
    },
  );
}

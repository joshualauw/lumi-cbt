import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> thought(String text, {String situation = 'At school'}) =>
      db.thoughtsDao.createThought(
        priority: ThoughtPriority.medium,
        situation: situation,
        anxiousThought: text,
        rating: 7,
        now: 1000,
      );

  Future<List<Exposure>> rows() =>
      (db.select(db.exposures)..orderBy([(e) => OrderingTerm.asc(e.id)])).get();

  // EX-024
  test('saving a thought and day twice leaves one exposure', () async {
    final id = await thought('I will fail');
    final dao = db.exposuresDao;
    await dao.saveExposure(
      thoughtId: id,
      day: '2026-12-08',
      score: 9,
      note: 'a',
    );
    await dao.saveExposure(
      thoughtId: id,
      day: '2026-12-08',
      score: 5,
      note: 'b',
    );

    final all = await rows();
    expect(all, hasLength(1));
    expect(all.single.score, 5);
    expect(all.single.note, 'b');
  });

  // EX-025, EX-026
  test(
    'several thoughts on a day and several days of a thought are kept',
    () async {
      final a = await thought('A');
      final b = await thought('B');
      final dao = db.exposuresDao;
      await dao.saveExposure(thoughtId: a, day: '2026-12-08', score: 9);
      await dao.saveExposure(thoughtId: b, day: '2026-12-08', score: 4);
      await dao.saveExposure(thoughtId: a, day: '2026-12-05', score: 6);

      expect(await rows(), hasLength(3));
    },
  );

  // EX-027
  test('an edit keeps the created time and moves the updated time', () async {
    final id = await thought('A');
    final dao = db.exposuresDao;
    await dao.saveExposure(
      thoughtId: id,
      day: '2026-12-08',
      score: 9,
      now: 1000,
    );
    await dao.saveExposure(
      thoughtId: id,
      day: '2026-12-08',
      score: 8,
      now: 2000,
    );

    final e = (await rows()).single;
    expect(e.createdAt, 1000);
    expect(e.updatedAt, 2000);
  });

  test('a score of 0 is stored and 11 or -1 is refused', () async {
    final id = await thought('A');
    final dao = db.exposuresDao;

    await dao.saveExposure(thoughtId: id, day: '2026-12-08', score: 0);
    expect((await rows()).single.score, 0);
    expect(
      () => dao.saveExposure(thoughtId: id, day: '2026-12-07', score: 11),
      throwsArgumentError,
    );
    expect(
      () => dao.saveExposure(thoughtId: id, day: '2026-12-07', score: -1),
      throwsArgumentError,
    );
    expect(await rows(), hasLength(1));
  });

  // EX-003
  test(
    'watchDay returns only that day, in the order added, with thought text',
    () async {
      final a = await thought('Thought A', situation: 'Sit A');
      final b = await thought('Thought B', situation: 'Sit B');
      final dao = db.exposuresDao;
      await dao.saveExposure(
        thoughtId: b,
        day: '2026-12-08',
        score: 4,
        now: 2000,
      );
      await dao.saveExposure(
        thoughtId: a,
        day: '2026-12-08',
        score: 9,
        now: 1000,
      );
      await dao.saveExposure(
        thoughtId: a,
        day: '2026-12-07',
        score: 6,
        now: 3000,
      );

      final day = await dao.watchDay('2026-12-08').first;

      expect(day.map((e) => e.anxiousThought), ['Thought A', 'Thought B']);
      expect(day.map((e) => e.situation), ['Sit A', 'Sit B']);
      expect(day.map((e) => e.exposure.score), [9, 4]);
    },
  );

  // EH-004, EH-007
  test('watchForThought is newest day first and only that thought', () async {
    final a = await thought('A');
    final b = await thought('B');
    final dao = db.exposuresDao;
    await dao.saveExposure(thoughtId: a, day: '2026-11-24', score: 3);
    await dao.saveExposure(thoughtId: a, day: '2026-12-08', score: 6);
    await dao.saveExposure(thoughtId: a, day: '2026-12-01', score: 4);
    await dao.saveExposure(thoughtId: b, day: '2026-12-09', score: 8);

    final list = await dao.watchForThought(a).first;

    expect(list.map((e) => e.day), ['2026-12-08', '2026-12-01', '2026-11-24']);
  });

  test('findForDay finds the exposure of a thought and day, or null', () async {
    final id = await thought('A');
    final dao = db.exposuresDao;
    expect(await dao.findForDay(id, '2026-12-08'), isNull);

    await dao.saveExposure(thoughtId: id, day: '2026-12-08', score: 7);

    expect((await dao.findForDay(id, '2026-12-08'))?.score, 7);
  });

  // EX-035
  test('a deleted exposure leaves no row and can be saved again', () async {
    final id = await thought('A');
    final dao = db.exposuresDao;
    await dao.saveExposure(
      thoughtId: id,
      day: '2026-12-08',
      score: 9,
      note: 'private',
    );
    final saved = (await rows()).single;

    await dao.deleteExposure(saved.id);
    expect(await rows(), isEmpty);

    await dao.saveExposure(thoughtId: id, day: '2026-12-08', score: 2);
    expect((await rows()).single.note, '');
  });

  // EX-036
  test('deleting a thought deletes its exposures', () async {
    final a = await thought('A');
    final b = await thought('B');
    final dao = db.exposuresDao;
    for (final d in ['2026-12-01', '2026-12-05', '2026-12-08']) {
      await dao.saveExposure(thoughtId: a, day: d, score: 5);
    }
    await dao.saveExposure(thoughtId: b, day: '2026-12-08', score: 5);

    await db.thoughtsDao.deleteThought(a);

    final left = await rows();
    expect(left.map((e) => e.thoughtId), [b]);
  });
}

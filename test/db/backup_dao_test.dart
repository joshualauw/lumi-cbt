import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> newThought(String text, {ThoughtPriority? priority}) =>
      db.thoughtsDao.createThought(
        priority: priority ?? ThoughtPriority.medium,
        situation: 'At school',
        anxiousThought: text,
        rating: 7,
        now: 1000,
      );

  group('readAll', () {
    // DB-006
    test('an empty database reads as three empty lists', () async {
      final snapshot = await db.backupDao.readAll();

      expect(snapshot.thoughts, isEmpty);
      expect(snapshot.beliefRatings, isEmpty);
      expect(snapshot.exerciseRecords, isEmpty);
      expect(snapshot.supplementItems, isEmpty);
    });

    // DB-008
    test('ratings and records carry their thought id', () async {
      final id = await newThought('I will fail');
      await db.thoughtsDao.addRating(thoughtId: id, value: 4, now: 2000);
      await db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: '{"statement":"x"}',
      );

      final snapshot = await db.backupDao.readAll();

      expect(snapshot.thoughts.single.id, id);
      expect(snapshot.beliefRatings.map((r) => r.thoughtId), [id, id]);
      expect(snapshot.beliefRatings.map((r) => r.value), [7, 4]);
      expect(snapshot.exerciseRecords.single.thoughtId, id);
      expect(snapshot.exerciseRecords.single.answers, '{"statement":"x"}');
    });

    // DB-005
    test('reading changes nothing', () async {
      final id = await newThought('I will fail');
      final before = await db.backupDao.readAll();

      await db.backupDao.readAll();
      final after = await db.backupDao.readAll();

      expect(after.thoughts, before.thoughts);
      expect(after.beliefRatings, before.beliefRatings);
      expect(after.thoughts.single.id, id);
    });
  });

  group('replaceAll', () {
    DatabaseSnapshot fileWith({int thoughtId = 50, int recordThoughtId = 50}) =>
        DatabaseSnapshot(
          thoughts: [
            Thought(
              id: thoughtId,
              situation: 'From file',
              anxiousThought: 'Imported thought',
              priority: ThoughtPriority.high,
              createdAt: 10,
              updatedAt: 10,
            ),
          ],
          beliefRatings: [
            BeliefRating(id: 1, thoughtId: thoughtId, value: 7, createdAt: 10),
            BeliefRating(id: 2, thoughtId: thoughtId, value: 4, createdAt: 20),
          ],
          exerciseRecords: [
            ExerciseRecord(
              id: 1,
              thoughtId: recordThoughtId,
              exercise: 'detective',
              answers: '{"statement":"x"}',
              createdAt: 10,
              updatedAt: 10,
            ),
          ],
        );

    // DB-020
    test('everything old is gone and only the file remains', () async {
      await newThought('Old one');
      await newThought('Old two');

      await db.backupDao.replaceAll(fileWith());

      final now = await db.backupDao.readAll();
      expect(now.thoughts.map((t) => t.anxiousThought), ['Imported thought']);
      expect(now.thoughts.single.id, 50);
      expect(now.beliefRatings, hasLength(2));
      expect(now.exerciseRecords, hasLength(1));
    });

    // DB-022, DB-023
    test('ratings and records stay tied to their thought', () async {
      await db.backupDao.replaceAll(fileWith());

      final ratings = await db.thoughtsDao.watchRatings(50).first;
      expect(ratings.map((r) => r.value), [4, 7]);
      final answers = await db.exerciseRecordsDao
          .watchRecord(50, 'detective')
          .first;
      expect(answers, '{"statement":"x"}');
    });

    // DB-030
    test('coping methods are replaced with everything else', () async {
      await db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'Old method',
      );

      await db.backupDao.replaceAll(
        DatabaseSnapshot(
          thoughts: const [],
          beliefRatings: const [],
          exerciseRecords: const [],
          supplementItems: [
            SupplementItem(
              id: 7,
              supplement: 'coping_kit',
              title: 'New method',
              details: 'How',
              createdAt: 10,
              updatedAt: 10,
            ),
          ],
        ),
      );

      final items = await db.supplementItemsDao.watchItems('coping_kit').first;
      expect(items.map((i) => i.title), ['New method']);
      expect(items.single.id, 7);
    });

    // DB-024
    test('a failure partway leaves the old data untouched', () async {
      await newThought('Old one');
      final before = await db.backupDao.readAll();

      await db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'Old method',
      );
      final beforeWithItems = await db.backupDao.readAll();

      await expectLater(
        db.backupDao.replaceAll(fileWith(recordThoughtId: 99)),
        throwsA(anything),
      );

      final after = await db.backupDao.readAll();
      expect(after.thoughts, before.thoughts);
      expect(after.beliefRatings, before.beliefRatings);
      expect(after.supplementItems, beforeWithItems.supplementItems);
      expect(after.supplementItems, hasLength(1));
    });

    test('a thought captured afterwards gets a fresh id', () async {
      await db.backupDao.replaceAll(fileWith());

      final id = await newThought('New one');

      expect(id, greaterThan(50));
    });
  });

  group('deleteAll', () {
    // DV-007
    test('all three tables are empty afterwards', () async {
      final id = await newThought('Old');
      await db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: '{}',
      );

      await db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'A method',
      );

      await db.backupDao.deleteAll();

      final snapshot = await db.backupDao.readAll();
      expect(snapshot.thoughts, isEmpty);
      expect(snapshot.beliefRatings, isEmpty);
      expect(snapshot.exerciseRecords, isEmpty);
      expect(snapshot.supplementItems, isEmpty);
    });

    // DV-009
    test('it works when nothing is stored', () async {
      await db.backupDao.deleteAll();

      expect((await db.backupDao.readAll()).thoughts, isEmpty);
    });

    // DV-008
    test('a failure partway leaves everything in place', () async {
      final id = await newThought('Old');
      await db.exerciseRecordsDao.saveRecord(
        thoughtId: id,
        exercise: 'detective',
        answers: '{}',
      );
      await db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'A method',
      );
      // Fails on the thoughts, after the records and ratings went.
      await db.customStatement(
        'CREATE TRIGGER block_delete BEFORE DELETE ON thoughts '
        "BEGIN SELECT RAISE(ABORT, 'no'); END",
      );

      await expectLater(db.backupDao.deleteAll(), throwsA(anything));

      final snapshot = await db.backupDao.readAll();
      expect(snapshot.thoughts, hasLength(1));
      expect(snapshot.beliefRatings, hasLength(1));
      expect(snapshot.exerciseRecords, hasLength(1));
      expect(snapshot.supplementItems, hasLength(1));
    });
  });
  group('diary entries', () {
    // DB-033, DB-034
    test(
      'readAll includes them and replaceAll swaps them for the snapshot',
      () async {
        await db.diaryEntriesDao.saveEntry(
          day: '2026-12-08',
          mood: 4,
          text: 'old',
        );
        final old = await db.backupDao.readAll();
        expect(old.diaryEntries.single.body, 'old');

        await db.backupDao.replaceAll(
          DatabaseSnapshot(
            thoughts: const [],
            beliefRatings: const [],
            exerciseRecords: const [],
            diaryEntries: [
              DiaryEntry(
                id: 7,
                day: '2026-12-03',
                mood: 2,
                body: 'new',
                createdAt: 1,
                updatedAt: 2,
              ),
            ],
          ),
        );

        final now = (await db.backupDao.readAll()).diaryEntries;
        expect(now.map((e) => (e.id, e.day, e.body)), [
          (7, '2026-12-03', 'new'),
        ]);
      },
    );

    // DV-012
    test('deleteAll clears them', () async {
      await db.diaryEntriesDao.saveEntry(day: '2026-12-08', mood: 4);

      await db.backupDao.deleteAll();

      expect((await db.backupDao.readAll()).diaryEntries, isEmpty);
    });

    // DB-024
    test('a replaceAll that fails keeps the old entries', () async {
      await db.diaryEntriesDao.saveEntry(day: '2026-12-08', mood: 4);
      const clash = DiaryEntry(
        id: 1,
        day: '2026-12-01',
        mood: 1,
        body: '',
        createdAt: 1,
        updatedAt: 1,
      );

      // Two rows with the same id make the insert fail partway.
      await expectLater(
        db.backupDao.replaceAll(
          const DatabaseSnapshot(
            thoughts: [],
            beliefRatings: [],
            exerciseRecords: [],
            diaryEntries: [clash, clash],
          ),
        ),
        throwsA(anything),
      );

      expect(
        (await db.backupDao.readAll()).diaryEntries.single.day,
        '2026-12-08',
      );
    });
  });
  group('exposures', () {
    // DB-043
    test(
      'readAll includes them and replaceAll swaps them for the snapshot',
      () async {
        final id = await newThought('I will fail');
        await db.exposuresDao.saveExposure(
          thoughtId: id,
          day: '2026-12-08',
          score: 9,
          note: 'old',
        );
        expect((await db.backupDao.readAll()).exposures.single.note, 'old');

        await db.backupDao.replaceAll(
          DatabaseSnapshot(
            thoughts: [
              Thought(
                id: 7,
                situation: 's',
                anxiousThought: 't',
                priority: null,
                createdAt: 1,
                updatedAt: 1,
              ),
            ],
            beliefRatings: const [],
            exerciseRecords: const [],
            exposures: [
              Exposure(
                id: 3,
                thoughtId: 7,
                day: '2026-12-03',
                score: 4,
                note: 'new',
                createdAt: 1,
                updatedAt: 2,
              ),
            ],
          ),
        );

        final now = (await db.backupDao.readAll()).exposures;
        expect(now.map((e) => (e.thoughtId, e.day, e.note)), [
          (7, '2026-12-03', 'new'),
        ]);
      },
    );

    // DV-013
    test('deleteAll clears them', () async {
      final id = await newThought('I will fail');
      await db.exposuresDao.saveExposure(
        thoughtId: id,
        day: '2026-12-08',
        score: 9,
      );

      await db.backupDao.deleteAll();

      expect((await db.backupDao.readAll()).exposures, isEmpty);
    });

    // DB-024
    test('a replaceAll that fails keeps the old exposures', () async {
      final id = await newThought('I will fail');
      await db.exposuresDao.saveExposure(
        thoughtId: id,
        day: '2026-12-08',
        score: 9,
      );
      final thought = Thought(
        id: 1,
        situation: 's',
        anxiousThought: 't',
        priority: null,
        createdAt: 1,
        updatedAt: 1,
      );

      // Two thoughts with the same id make the insert fail partway.
      await expectLater(
        db.backupDao.replaceAll(
          DatabaseSnapshot(
            thoughts: [thought, thought],
            beliefRatings: const [],
            exerciseRecords: const [],
          ),
        ),
        throwsA(anything),
      );

      expect((await db.backupDao.readAll()).exposures.single.day, '2026-12-08');
    });
  });

  group('exposure comparisons', () {
    // DB-069, DV-016
    test('exposure comparisons round trip through replaceAll and clear on deleteAll', () async {
      final thoughtId = await newThought('I will freeze');
      await db.exposuresDao.saveExposure(
        thoughtId: thoughtId,
        day: '2026-12-08',
        score: 8,
        note: 'Spoke fine',
        now: 100,
      );
      final exposure = (await db.exposuresDao.findForDay(
        thoughtId,
        '2026-12-08',
      ))!;
      await db.exposureComparisonsDao.saveComparison(
        exposureId: exposure.id,
        exercise: 'detective',
        text: 'It went calmer than expected',
        now: 200,
      );

      final exported = await db.backupDao.readAll();
      expect(exported.exposureComparisons, hasLength(1));
      expect(
        exported.exposureComparisons.single.body,
        'It went calmer than expected',
      );

      await db.backupDao.deleteAll();
      expect((await db.backupDao.readAll()).exposureComparisons, isEmpty);

      await db.backupDao.replaceAll(exported);
      final restored = await db.backupDao.readAll();
      expect(restored.exposureComparisons, hasLength(1));
      expect(restored.exposureComparisons.single.exposureId, exposure.id);
      expect(restored.exposureComparisons.single.exercise, 'detective');
      expect(
        restored.exposureComparisons.single.body,
        'It went calmer than expected',
      );
    });
  });
}

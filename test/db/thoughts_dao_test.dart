import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  late AppDatabase db;
  late ThoughtsDao dao;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    dao = db.thoughtsDao;
  });

  tearDown(() async {
    await db.close();
  });

  Future<int> ratingCount() async {
    final rows = await db.select(db.beliefRatings).get();
    return rows.length;
  }

  // TC-001
  test('capture stores the thought and its first rating', () async {
    final id = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 'Before the exam',
      anxiousThought: 'I will fail',
      rating: 7,
      now: 1000,
    );

    final thought = await dao.watchThought(id).first;
    expect(thought, isNotNull);
    expect(thought!.situation, 'Before the exam');
    expect(thought.anxiousThought, 'I will fail');
    expect(thought.createdAt, 1000);
    expect(thought.currentRating, 7);
    expect(await ratingCount(), 1);
  });

  // TL-002
  test('lists newest first, with a stable tie-break', () async {
    final a = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 'a',
      anxiousThought: 'a',
      rating: 1,
      now: 100,
    );
    final b = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 'b',
      anxiousThought: 'b',
      rating: 2,
      now: 200,
    );
    final c = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 'c',
      anxiousThought: 'c',
      rating: 3,
      now: 200,
    );

    final list = await dao.watchThoughts().first;

    expect(list.map((t) => t.id), [c, b, a]);
  });

  // TL-004
  test('the current rating is the most recent one', () async {
    final id = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 's',
      anxiousThought: 't',
      rating: 8,
      now: 100,
    );
    await db
        .into(db.beliefRatings)
        .insert(
          BeliefRatingsCompanion.insert(
            thoughtId: id,
            value: 3,
            createdAt: 500,
          ),
        );
    expect((await dao.watchThought(id).first)!.currentRating, 3);

    // Same millisecond: the later row wins.
    await db
        .into(db.beliefRatings)
        .insert(
          BeliefRatingsCompanion.insert(
            thoughtId: id,
            value: 4,
            createdAt: 500,
          ),
        );
    expect((await dao.watchThought(id).first)!.currentRating, 4);
    expect((await dao.watchThoughts().first).single.currentRating, 4);
  });

  // TC-008
  test('updating the text leaves the rating alone', () async {
    final id = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 'old situation',
      anxiousThought: 'old thought',
      rating: 6,
      now: 100,
    );

    await dao.updateThoughtText(
      id,
      priority: ThoughtPriority.medium,
      situation: 'new situation',
      anxiousThought: 'new thought',
      now: 900,
    );

    final thought = (await dao.watchThought(id).first)!;
    expect(thought.situation, 'new situation');
    expect(thought.anxiousThought, 'new thought');
    expect(thought.createdAt, 100);
    expect(thought.updatedAt, 900);
    expect(thought.currentRating, 6);
    expect(await ratingCount(), 1);
  });

  test('the database rejects a rating outside 0 to 10', () async {
    final id = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 's',
      anxiousThought: 't',
      rating: 5,
    );

    expect(
      () => db
          .into(db.beliefRatings)
          .insert(
            BeliefRatingsCompanion.insert(
              thoughtId: id,
              value: 11,
              createdAt: 1,
            ),
          ),
      throwsA(isA<Object>()),
    );
    expect(await ratingCount(), 1);
  });

  // TC-012, TC-014
  test('deleting a thought removes it and all of its ratings', () async {
    final id = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 's',
      anxiousThought: 't',
      rating: 5,
      now: 100,
    );
    await db
        .into(db.beliefRatings)
        .insert(
          BeliefRatingsCompanion.insert(
            thoughtId: id,
            value: 2,
            createdAt: 200,
          ),
        );
    final other = await dao.createThought(
      priority: ThoughtPriority.medium,
      situation: 'keep',
      anxiousThought: 'keep',
      rating: 9,
      now: 300,
    );
    expect(await ratingCount(), 3);

    await dao.deleteThought(id);

    expect(await dao.watchThought(id).first, isNull);
    expect((await dao.watchThoughts().first).map((t) => t.id), [other]);
    expect(await ratingCount(), 1);
    final texts = await db.select(db.thoughts).get();
    expect(texts.map((t) => t.situation), ['keep']);
  });

  group('when it happened', () {
    Future<int> save(String label, {int? happenedAt, required int now}) =>
        dao.createThought(
          priority: ThoughtPriority.medium,
          situation: label,
          anxiousThought: label,
          rating: 5,
          happenedAt: happenedAt,
          now: now,
        );

    test('defaults to the moment of saving', () async {
      final id = await save('a', now: 1000);

      final thought = (await dao.watchThought(id).first)!;
      expect(thought.happenedAt, 1000);
      expect(thought.createdAt, 1000);
    });

    // TC-030
    test('an earlier moment is kept apart from the save time', () async {
      final id = await save('a', happenedAt: 400, now: 1000);

      final thought = (await dao.watchThought(id).first)!;
      expect(thought.happenedAt, 400);
      expect(thought.createdAt, 1000);
      // The first rating is stamped when it was really given.
      final ratings = await db.select(db.beliefRatings).get();
      expect(ratings.single.createdAt, 1000);
    });

    // TL-002, TL-022, ET-016
    test(
      'the list is ordered by when it happened, not when it was saved',
      () async {
        final older = await save('older', happenedAt: 100, now: 3000);
        final newer = await save('newer', happenedAt: 500, now: 2000);

        final ids = (await dao.watchThoughts().first).map((t) => t.id);

        // "older" was saved last but happened first, so it is listed last.
        expect(ids, [newer, older]);
      },
    );

    test('ties fall back to the save time, then the id', () async {
      final first = await save('first', happenedAt: 500, now: 1000);
      final second = await save('second', happenedAt: 500, now: 2000);
      final third = await save('third', happenedAt: 500, now: 2000);

      final ids = (await dao.watchThoughts().first).map((t) => t.id);

      expect(ids, [third, second, first]);
    });

    // TC-030
    test('updating with a new moment changes only it and updatedAt', () async {
      final id = await save('a', happenedAt: 400, now: 1000);

      await dao.updateThoughtText(
        id,
        priority: ThoughtPriority.medium,
        situation: 'a',
        anxiousThought: 'a',
        happenedAt: 700,
        now: 5000,
      );

      final thought = (await dao.watchThought(id).first)!;
      expect(thought.happenedAt, 700);
      expect(thought.updatedAt, 5000);
      expect(thought.createdAt, 1000);
      expect(thought.currentRating, 5);
      final ratings = await db.select(db.beliefRatings).get();
      expect(ratings, hasLength(1));
      expect(ratings.single.createdAt, 1000);
    });

    test('updating without a moment leaves it alone', () async {
      final id = await save('a', happenedAt: 400, now: 1000);

      await dao.updateThoughtText(
        id,
        priority: ThoughtPriority.medium,
        situation: 'new',
        anxiousThought: 'new',
        now: 5000,
      );

      final thought = (await dao.watchThought(id).first)!;
      expect(thought.happenedAt, 400);
      expect(thought.situation, 'new');
    });
  });

  group('rescore', () {
    // RE-009
    test('adds a rating and keeps the earlier one, newest first', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 's',
        anxiousThought: 't',
        rating: 7,
        now: 1000,
      );

      await dao.addRating(thoughtId: id, value: 4, now: 2000);

      final ratings = await dao.watchRatings(id).first;
      expect(ratings.map((r) => r.value), [4, 7]);
      expect(ratings.map((r) => r.createdAt), [2000, 1000]);
      expect((await dao.watchThought(id).first)!.currentRating, 4);
    });

    test('a same-millisecond tie lists the later insert first', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 's',
        anxiousThought: 't',
        rating: 7,
        now: 1000,
      );

      await dao.addRating(thoughtId: id, value: 2, now: 1000);

      final ratings = await dao.watchRatings(id).first;
      expect(ratings.first.value, 2);
      expect((await dao.watchThought(id).first)!.currentRating, 2);
    });

    // RE-010
    test('stamps the moment given and leaves the thought alone', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 's',
        anxiousThought: 't',
        rating: 7,
        happenedAt: 100,
        now: 1000,
      );

      await dao.addRating(thoughtId: id, value: 3, now: 9000);

      expect((await dao.watchRatings(id).first).first.createdAt, 9000);
      final thought = (await dao.watchThought(id).first)!;
      expect(thought.happenedAt, 100);
      expect(thought.updatedAt, 1000);
      expect(thought.createdAt, 1000);
    });

    test('rejects a rating outside 0 to 10', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 's',
        anxiousThought: 't',
        rating: 7,
      );

      await expectLater(
        dao.addRating(thoughtId: id, value: 11),
        throwsA(isA<Exception>()),
      );
      expect(await dao.watchRatings(id).first, hasLength(1));
    });
  });

  group('first rating and count', () {
    // TL-028
    test('a thought rated 8, 6, 10 and 4', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 's',
        anxiousThought: 't',
        rating: 8,
        now: 1000,
      );
      for (final (i, value) in [6, 10, 4].indexed) {
        await dao.addRating(thoughtId: id, value: value, now: 2000 + i);
      }

      final thought = (await dao.watchThoughts().first).single;
      expect(thought.firstRating, 8);
      expect(thought.currentRating, 4);
      expect(thought.ratingCount, 4);
    });

    test('a single rating is both first and current', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.medium,
        situation: 's',
        anxiousThought: 't',
        rating: 8,
        now: 1000,
      );

      final thought = (await dao.watchThought(id).first)!;
      expect(thought.firstRating, 8);
      expect(thought.currentRating, 8);
      expect(thought.ratingCount, 1);
    });
  });

  group('priority', () {
    // TC-039
    test('a created thought keeps its priority', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.high,
        situation: 'Before the exam',
        anxiousThought: 'I will fail',
        rating: 7,
        now: 1000,
      );

      expect(
        (await dao.watchThought(id).first)!.priority,
        ThoughtPriority.high,
      );
    });

    // TC-044, TC-045
    test('an edit changes it in place and leaves the ratings alone', () async {
      final id = await dao.createThought(
        priority: ThoughtPriority.low,
        situation: 's',
        anxiousThought: 't',
        rating: 7,
        now: 1000,
      );
      await dao.addRating(thoughtId: id, value: 4, now: 2000);

      for (final priority in [ThoughtPriority.high, ThoughtPriority.medium]) {
        await dao.updateThoughtText(
          id,
          situation: 's',
          anxiousThought: 't',
          priority: priority,
          now: 3000,
        );
      }

      final thought = (await dao.watchThought(id).first)!;
      expect(thought.priority, ThoughtPriority.medium);
      expect(thought.firstRating, 7);
      expect(thought.currentRating, 4);
      expect(thought.ratingCount, 2);
      expect(thought.createdAt, 1000);
    });

    test(
      'a thought saved before priority existed reads back as none',
      () async {
        final id = await dao.createThought(
          priority: ThoughtPriority.low,
          situation: 's',
          anxiousThought: 't',
          rating: 7,
          now: 1000,
        );
        await db.customStatement('UPDATE thoughts SET priority = NULL');

        expect((await dao.watchThought(id).first)!.priority, isNull);
      },
    );
  });
}

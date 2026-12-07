import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';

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
      situation: 'a',
      anxiousThought: 'a',
      rating: 1,
      now: 100,
    );
    final b = await dao.createThought(
      situation: 'b',
      anxiousThought: 'b',
      rating: 2,
      now: 200,
    );
    final c = await dao.createThought(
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
      situation: 'old situation',
      anxiousThought: 'old thought',
      rating: 6,
      now: 100,
    );

    await dao.updateThoughtText(
      id,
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
}

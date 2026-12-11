import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_list_query.dart';

ThoughtSummary _thought({
  required int id,
  String situation = 'Situation',
  String anxiousThought = 'Thought',
  required int createdAt,
  int rating = 5,
  ThoughtPriority? priority = ThoughtPriority.medium,
}) {
  return ThoughtSummary(
    id: id,
    situation: situation,
    anxiousThought: anxiousThought,
    createdAt: createdAt,
    updatedAt: createdAt,
    currentRating: rating,
    priority: priority,
  );
}

void main() {
  final sample = [
    _thought(
      id: 1,
      situation: 'Before presenting',
      anxiousThought: 'I will freeze',
      createdAt: 1000,
      rating: 8,
      priority: ThoughtPriority.high,
    ),
    _thought(
      id: 2,
      situation: 'Before the exam',
      anxiousThought: 'I will fail',
      createdAt: 2000,
      rating: 6,
      priority: ThoughtPriority.medium,
    ),
    _thought(
      id: 3,
      situation: 'At the cafe',
      anxiousThought: 'Everyone is staring',
      createdAt: 3000,
      rating: 3,
      priority: ThoughtPriority.low,
    ),
    _thought(
      id: 4,
      situation: 'Legacy note',
      anxiousThought: 'Old worry',
      createdAt: 4000,
      rating: 9,
      priority: null,
    ),
  ];

  // TL-078, TL-073, TL-002
  test(
    'priorityHighest orders High, Medium, Low, then null; ties newest first',
    () {
      final tied = [
        _thought(id: 1, createdAt: 1000, priority: ThoughtPriority.high),
        _thought(id: 2, createdAt: 3000, priority: ThoughtPriority.high),
        _thought(id: 3, createdAt: 4000, priority: ThoughtPriority.low),
        _thought(id: 4, createdAt: 5000, priority: null),
      ];

      final result = applyThoughtListQuery(
        tied,
        query: '',
        sort: ThoughtSort.priorityHighest,
      );

      expect(result.map((t) => t.id), [2, 1, 3, 4]);
    },
  );

  // TL-073
  test('priorityLowest orders Low, Medium, High, with null still last', () {
    final result = applyThoughtListQuery(
      sample,
      query: '',
      sort: ThoughtSort.priorityLowest,
    );

    expect(result.map((t) => t.id), [3, 2, 1, 4]);
  });

  // TL-071
  test('createdNewest and createdOldest sort by createdAt', () {
    final newest = applyThoughtListQuery(
      sample,
      query: '',
      sort: ThoughtSort.createdNewest,
    );
    final oldest = applyThoughtListQuery(
      sample,
      query: '',
      sort: ThoughtSort.createdOldest,
    );

    expect(newest.map((t) => t.id), [4, 3, 2, 1]);
    expect(oldest.map((t) => t.id), [1, 2, 3, 4]);
  });

  // TL-072
  test(
    'beliefHighest and beliefLowest sort by rating with newest-first tie break',
    () {
      final tied = [
        _thought(id: 1, createdAt: 1000, rating: 7),
        _thought(id: 2, createdAt: 2000, rating: 7),
        _thought(id: 3, createdAt: 500, rating: 9),
        _thought(id: 4, createdAt: 3000, rating: 2),
      ];

      final highest = applyThoughtListQuery(
        tied,
        query: '',
        sort: ThoughtSort.beliefHighest,
      );
      final lowest = applyThoughtListQuery(
        tied,
        query: '',
        sort: ThoughtSort.beliefLowest,
      );

      expect(highest.map((t) => t.id), [3, 2, 1, 4]);
      expect(lowest.map((t) => t.id), [4, 2, 1, 3]);
    },
  );

  // TL-062, TL-063, TL-064
  test('search matches anxious thought and situation case-insensitively', () {
    expect(
      applyThoughtListQuery(
        sample,
        query: '  FREEZE ',
        sort: ThoughtSort.priorityHighest,
      ).map((t) => t.id),
      [1],
    );
    expect(
      applyThoughtListQuery(
        sample,
        query: 'ExAm',
        sort: ThoughtSort.priorityHighest,
      ).map((t) => t.id),
      [2],
    );
    expect(
      applyThoughtListQuery(
        sample,
        query: '   ',
        sort: ThoughtSort.createdNewest,
      ).map((t) => t.id),
      [4, 3, 2, 1],
    );
  });

  // TL-075
  test('search and sort apply together', () {
    final result = applyThoughtListQuery(
      sample,
      query: 'before',
      sort: ThoughtSort.beliefLowest,
    );

    expect(result.map((t) => t.id), [2, 1]);
  });
}

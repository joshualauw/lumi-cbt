import '../../../db/daos/thoughts_dao.dart';
import '../../../db/tables/thoughts.dart';

/// Top-level sort category shown in level 1 of the thought sort dropdown.
enum ThoughtSortCategory {
  createdDate('Created date'),
  beliefRating('Belief rating'),
  priority('Priority');

  const ThoughtSortCategory(this.label);

  final String label;

  List<ThoughtSort> get options => switch (this) {
    ThoughtSortCategory.createdDate => const [
      ThoughtSort.createdNewest,
      ThoughtSort.createdOldest,
    ],
    ThoughtSortCategory.beliefRating => const [
      ThoughtSort.beliefHighest,
      ThoughtSort.beliefLowest,
    ],
    ThoughtSortCategory.priority => const [
      ThoughtSort.priorityHighest,
      ThoughtSort.priorityLowest,
    ],
  };
}

/// One concrete sort order for the Thoughts list.
enum ThoughtSort {
  createdNewest(ThoughtSortCategory.createdDate, 'Newest'),
  createdOldest(ThoughtSortCategory.createdDate, 'Oldest'),
  beliefHighest(ThoughtSortCategory.beliefRating, 'Highest'),
  beliefLowest(ThoughtSortCategory.beliefRating, 'Lowest'),
  priorityHighest(ThoughtSortCategory.priority, 'Highest'),
  priorityLowest(ThoughtSortCategory.priority, 'Lowest');

  const ThoughtSort(this.category, this.optionLabel);

  final ThoughtSortCategory category;
  final String optionLabel;
}

/// Session state for searching and sorting the Thoughts list.
class ThoughtListQueryState {
  const ThoughtListQueryState({
    this.query = '',
    this.sort = ThoughtSort.priorityHighest,
  });

  final String query;
  final ThoughtSort sort;

  ThoughtListQueryState copyWith({String? query, ThoughtSort? sort}) {
    return ThoughtListQueryState(
      query: query ?? this.query,
      sort: sort ?? this.sort,
    );
  }
}

int _priorityRank(ThoughtPriority p) => switch (p) {
  ThoughtPriority.low => 0,
  ThoughtPriority.medium => 1,
  ThoughtPriority.high => 2,
};

int _newestFirst(ThoughtSummary a, ThoughtSummary b) {
  final byDate = b.createdAt.compareTo(a.createdAt);
  return byDate != 0 ? byDate : b.id.compareTo(a.id);
}

int _compareByPriority(
  ThoughtSummary a,
  ThoughtSummary b, {
  required bool highestFirst,
}) {
  final ap = a.priority;
  final bp = b.priority;
  if (ap == null && bp == null) return _newestFirst(a, b);
  if (ap == null) return 1;
  if (bp == null) return -1;
  final cmp = highestFirst
      ? _priorityRank(bp).compareTo(_priorityRank(ap))
      : _priorityRank(ap).compareTo(_priorityRank(bp));
  return cmp != 0 ? cmp : _newestFirst(a, b);
}

/// Filters [thoughts] by case-insensitive substring match on both situation
/// and anxious thought, then orders them by [sort].
List<ThoughtSummary> applyThoughtListQuery(
  List<ThoughtSummary> thoughts, {
  required String query,
  required ThoughtSort sort,
}) {
  final needle = query.trim().toLowerCase();
  final filtered = needle.isEmpty
      ? List<ThoughtSummary>.of(thoughts)
      : [
          for (final t in thoughts)
            if (t.situation.toLowerCase().contains(needle) ||
                t.anxiousThought.toLowerCase().contains(needle))
              t,
        ];

  filtered.sort(
    (a, b) => switch (sort) {
      ThoughtSort.createdNewest => _newestFirst(a, b),
      ThoughtSort.createdOldest => () {
        final byDate = a.createdAt.compareTo(b.createdAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      }(),
      ThoughtSort.beliefHighest => () {
        final cmp = b.currentRating.compareTo(a.currentRating);
        return cmp != 0 ? cmp : _newestFirst(a, b);
      }(),
      ThoughtSort.beliefLowest => () {
        final cmp = a.currentRating.compareTo(b.currentRating);
        return cmp != 0 ? cmp : _newestFirst(a, b);
      }(),
      ThoughtSort.priorityHighest => _compareByPriority(
        a,
        b,
        highestFirst: true,
      ),
      ThoughtSort.priorityLowest => _compareByPriority(
        a,
        b,
        highestFirst: false,
      ),
    },
  );

  return filtered;
}

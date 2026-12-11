import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/thoughts_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/thought_list_query.dart';

/// The thoughts DAO of the app database.
final thoughtsDaoProvider = Provider<ThoughtsDao>(
  (ref) => ref.watch(databaseProvider).thoughtsDao,
);

/// Every saved thought, newest first. Updates itself after a write.
final thoughtsProvider = StreamProvider<List<ThoughtSummary>>(
  (ref) => ref.watch(thoughtsDaoProvider).watchThoughts(),
);

/// One thought by id; the value is null when there is no such thought (for
/// example right after it was deleted).
final thoughtProvider = StreamProvider.family<ThoughtSummary?, int>(
  (ref, id) => ref.watch(thoughtsDaoProvider).watchThought(id),
);

/// A thought's belief ratings, newest first.
final ratingHistoryProvider = StreamProvider.family<List<BeliefRating>, int>(
  (ref, id) => ref.watch(thoughtsDaoProvider).watchRatings(id),
);

/// Session-only search query and sort order for the Thoughts list.
class ThoughtListQueryNotifier extends Notifier<ThoughtListQueryState> {
  @override
  ThoughtListQueryState build() => const ThoughtListQueryState();

  void setQuery(String query) {
    state = state.copyWith(query: query);
  }

  void setSort(ThoughtSort sort) {
    state = state.copyWith(sort: sort);
  }
}

final thoughtListQueryProvider =
    NotifierProvider<ThoughtListQueryNotifier, ThoughtListQueryState>(
      ThoughtListQueryNotifier.new,
    );

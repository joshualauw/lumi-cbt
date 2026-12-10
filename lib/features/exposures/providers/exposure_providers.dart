import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/exposures_dao.dart';
import '../../../db/database_provider.dart';

/// The exposures DAO of the app database.
final exposuresDaoProvider = Provider<ExposuresDao>(
  (ref) => ref.watch(databaseProvider).exposuresDao,
);

/// The exposures of one day (`YYYY-MM-DD`) with their thoughts' texts, in the
/// order they were added. Updates itself after a write.
final exposuresForDayProvider =
    StreamProvider.family<List<ExposureOnDay>, String>(
      (ref, day) => ref.watch(exposuresDaoProvider).watchDay(day),
    );

/// The exposures of one thought, newest day first.
final exposuresForThoughtProvider = StreamProvider.family<List<Exposure>, int>(
  (ref, thoughtId) =>
      ref.watch(exposuresDaoProvider).watchForThought(thoughtId),
);

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/exposure_comparisons_dao.dart';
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

/// One exposure by id, or null when deleted or missing.
final exposureProvider = StreamProvider.family<Exposure?, int>(
  (ref, id) => ref.watch(exposuresDaoProvider).watchById(id),
);

/// The exposure comparisons DAO of the app database.
final exposureComparisonsDaoProvider = Provider<ExposureComparisonsDao>(
  (ref) => ref.watch(databaseProvider).exposureComparisonsDao,
);

/// All saved comparisons for one exposure, keyed by exercise key.
final exposureComparisonsProvider =
    StreamProvider.family<Map<String, ExposureComparison>, int>(
      (ref, exposureId) => ref
          .watch(exposureComparisonsDaoProvider)
          .watchForExposure(exposureId),
    );

/// One saved comparison for an exposure and exercise, or null when not
/// compared.
final exposureComparisonProvider =
    StreamProvider.family<
      ExposureComparison?,
      ({int exposureId, String exerciseKey})
    >(
      (ref, key) => ref
          .watch(exposureComparisonsDaoProvider)
          .watchOne(key.exposureId, key.exerciseKey),
    );

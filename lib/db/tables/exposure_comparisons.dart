import 'package:drift/drift.dart';

import 'exposures.dart';

/// One reflection comparing an exposure against one attempted exercise on the
/// parent thought. At most one per exposure and exercise. Deleted with its
/// exposure, and cleaned up when that exercise record is deleted from the
/// thought. Timestamps are epoch milliseconds.
@TableIndex(
  name: 'exposure_comparisons_exposure_exercise_idx',
  columns: {#exposureId, #exercise},
  unique: true,
)
@TableIndex(name: 'exposure_comparisons_exposure_idx', columns: {#exposureId})
class ExposureComparisons extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get exposureId =>
      integer().references(Exposures, #id, onDelete: KeyAction.cascade)();
  TextColumn get exercise => text()();
  TextColumn get body => text().named('text')();
  IntColumn get createdAt => integer()();
  IntColumn get updatedAt => integer()();
}

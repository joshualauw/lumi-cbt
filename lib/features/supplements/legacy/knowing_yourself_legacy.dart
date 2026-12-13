import '../logic/knowing_yourself.dart';

/// Maps legacy or unrecognized `things_i_like` `details` values to `good` so
/// pre-remake rows and older backups remain intact.
KnowingYourselfCategory resolveKnowingYourselfCategory(String details) {
  return KnowingYourselfCategory.fromStorageKey(details) ??
      KnowingYourselfCategory.good;
}

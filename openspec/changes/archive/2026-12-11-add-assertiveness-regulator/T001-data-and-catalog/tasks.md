# Tasks

## 1. Key and Pure-Dart Logic

- [x] 1.1 [feat] Add `SupplementKeys.assertivenessRegulator` (`'assertiveness_regulator'`) in `lib/features/supplements/logic/supplement_keys.dart` and create `lib/features/supplements/logic/assertiveness_regulator.dart` with `AssertivenessMode` (`passive`, `assertive`, `aggressive`), section headings (`I'm more passive in situations where`, `I'm more assertive in situations where`, `I'm more aggressive in situations where`), `AssertivenessEntries`, `groupAssertivenessItems`, and `cleanAssertivenessEntries`; verify with `flutter analyze`
- [x] 1.2 [test] Add unit tests in `test/features/supplements/logic/assertiveness_regulator_test.dart` covering grouping in order per mode, ignoring unknown mode keys, trimming whitespace, dropping blank lines, and unlimited item counts; verify `flutter test test/features/supplements/logic/assertiveness_regulator_test.dart` passes (covers AR-002, AR-009, AR-012)

## 2. DAO and Riverpod Provider

- [x] 2.1 [feat] Add `SupplementItemsDao.replaceEntries(String supplement, List<({String title, String details})> entries, {int? now})` in `lib/db/daos/supplement_items_dao.dart` to atomically replace a supplement's items in order with their `details` mode key, and expose `assertivenessRegulatorProvider` in `lib/features/supplements/providers/supplement_providers.dart`; verify with `flutter analyze`
- [x] 2.2 [test] Add DAO and backup round-trip tests in `test/db/daos/supplement_items_dao_test.dart` verifying `replaceEntries` atomicity, order preservation, independence from thought deletion, Backup export/import round trip, and Delete everything clearing; verify `flutter test test/db/daos/supplement_items_dao_test.dart` passes (covers AR-011, AR-013, AR-015, AR-016, AR-017)

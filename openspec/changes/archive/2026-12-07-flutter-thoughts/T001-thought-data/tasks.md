# Tasks

Scenario codes come from the existing `thought-capture` and `thought-list` specs, because this change rebuilds that behavior and adds no spec delta. Scenarios that are purely about screens (for example TC-006, TC-007, TC-010) are covered in T002 and T003. Nothing is committed unless the user asks.

## 1. Tables and migration

- [x] 1.1 [feat] Add `lib/db/tables/thoughts.dart` with `Thoughts` and `BeliefRatings` (cascade foreign key, CHECK 0 to 10 on `value`, index on `thoughtId`, `createdAt`, timestamps as integer milliseconds) and register them on `AppDatabase`; verify `dart run build_runner build` succeeds and `flutter analyze` passes
- [x] 1.2 [feat] Set `schemaVersion` to 2, turn on `PRAGMA foreign_keys = ON` in `beforeOpen`, and wire `onUpgrade` to the generated step migration; run `dart run drift_dev make-migrations`; verify `drift_schemas/default/drift_schema_v2.json` and the generated steps file exist and `flutter analyze` passes
- [x] 1.3 [test] Add a migration test using the generated schema helpers: a version 1 database upgrades to 2 with both tables present, and a fresh version 2 database has the same schema; verify `flutter test test/db` passes

## 2. Data access

- [x] 2.1 [feat] Add `ThoughtSummary` and `ThoughtsDao` in `lib/db/daos/thoughts_dao.dart` (`createThought` in one transaction with its first rating, `watchThoughts` newest first by `createdAt` then `id`, `watchThought`, `updateThoughtText`, `deleteThought`) attached to `AppDatabase`; verify code generation and `flutter analyze` pass
- [x] 2.2 [test] Add `test/db/thoughts_dao_test.dart` against an in-memory database: capture stores the thought and its first rating (covers TC-001), newest first with a stable tie-break (covers TL-002), the current rating is the latest one (covers TL-004), a text update leaves the rating alone (covers TC-008), a rating of 11 is rejected by the database, delete removes the thought (covers TC-012) and all of its ratings (covers TC-014); verify `flutter test test/db` passes

## 3. Input rules and formatting

- [x] 3.1 [feat] Add `lib/features/thoughts/logic/thought_input.dart`: trim then require situation and anxious thought, rating a whole number 0 to 10, one message per field; verify `flutter analyze` passes
- [x] 3.2 [test] Add `test/features/thoughts/logic/thought_input_test.dart`: valid input passes, empty situation and empty anxious thought each fail on that field, spaces-only counts as empty, a rating outside 0 to 10 or not whole fails; verify tests pass (covers TC-002, TC-003, TC-005, TC-009)
- [x] 3.3 [feat] Add `lib/features/thoughts/logic/thought_date.dart` with a short date ("6 Dec") and a full date ("6 December 2026"), English day-month order on every device; verify `flutter analyze` passes
- [x] 3.4 [test] Add `test/features/thoughts/logic/thought_date_test.dart` for both formats, including a single-digit day and the year boundary; verify tests pass (covers TL-001, the date part)

## 4. Providers

- [x] 4.1 [feat] Add `lib/features/thoughts/providers/thought_providers.dart` with `thoughtsProvider` and a family `thoughtProvider` (null for a missing thought); verify `flutter analyze` passes
- [x] 4.2 [test] Add `test/features/thoughts/providers/thought_providers_test.dart` with a `ProviderContainer` over an in-memory database: the list emits after a capture and after a delete, and the single provider emits null once its thought is deleted; verify tests pass (covers TC-001, TC-012)

# Tasks

Nothing is committed unless the user asks. DAO and provider tests use a Drift in-memory database in plain `test()`. Comments follow `AGENTS.md`: under 50 words, only for complex logic.

## 1. Data access

- [x] 1.1 [feat] Add `addRating({thoughtId, value, now})` and `watchRatings(thoughtId)` (newest first by `created_at` then `id`) to `ThoughtsDao`, leaving the thought row untouched; verify `dart run build_runner build` and `flutter analyze` pass
- [x] 1.2 [feat] Add `ratingHistoryProvider` (a family by thought id) to `lib/features/thoughts/providers/thought_providers.dart`; verify `flutter analyze` passes
- [x] 1.3 [test] Extend `test/db/thoughts_dao_test.dart` and `thought_providers_test.dart`: a rescore adds a second rating and keeps the first, the newest is first and equals `currentRating`, a same-millisecond tie is broken by id, the rating's time is the moment given even when the thought happened earlier, the thought's `updatedAt` and `happenedAt` do not change, a value of 11 is rejected, and the provider emits the new list after a rescore; verify `flutter test test/db test/features/thoughts/providers` passes (covers RE-009, RE-010)

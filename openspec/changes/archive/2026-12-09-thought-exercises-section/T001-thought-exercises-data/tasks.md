# Tasks

## 1. Query and provider

- [x] 1.1 [feat] In `lib/db/daos/exercise_records_dao.dart` add `watchRecordsForThought(int thoughtId)` returning `Stream<Map<String, String>>` of exercise key to answers text; verify `dart run build_runner build` leaves no diff to the committed `*.g.dart` and `flutter analyze` is clean
- [x] 1.2 [test] Add to `test/db/exercise_records_dao_test.dart`: only the given thought's records appear, each under its exercise key, the stream updates after a save and after a delete, and a thought with no record gives an empty map; verify the tests pass (covers TD-041, TD-059)
- [x] 1.3 [feat] In `exercise_providers.dart` add `ThoughtExercise` (an `ExerciseInfo` and its `Doneness`) and `thoughtExercisesProvider`, a `StreamProvider.family<List<ThoughtExercise>, int>` that walks `exerciseCatalog`, keeps the exercises with a record for the thought, evaluates each record with its parts, and ignores unknown stored keys; verify `flutter analyze` is clean
- [x] 1.4 [test] Add provider tests in `test/features/exercises/providers/exercise_providers_test.dart`: no record gives an empty list, records come in catalog order, each carries the right doneness (an empty record is 0 of n, a Control check with In my control is 2 of 2 with the let-go part not applicable), a save changes the doneness and a new record adds an entry, an unknown key is ignored; verify the tests pass (covers TD-042, TD-043, TD-046, TD-047, TD-048, TD-052, TD-060, TD-061)
- [x] 1.5 [test] Run `flutter analyze` and `flutter test test/db test/features/exercises`; verify both pass (covers TD-041)

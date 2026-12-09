# Tasks

## 1. Summary fields

- [x] 1.1 [refactor] Remove `firstRating`, `ratingCount` and their subqueries from `ThoughtSummary`, `_summarySql` and `_toSummary` in `thoughts_dao.dart`; verify `dart run build_runner build` needs no change (raw SQL) and `flutter analyze` is clean
- [x] 1.2 [test] Update `thoughts_dao_test.dart`, `belief_rating_card_test.dart` and `picker_order_test.dart` to the smaller summary; verify the full suite passes (covers TL-001, TL-025)

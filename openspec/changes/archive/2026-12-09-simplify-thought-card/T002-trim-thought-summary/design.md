---
status: done
depends_on: [T001]
---

# Design

## Context

After T001 nothing reads `ThoughtSummary.firstRating` or `ratingCount`; the list was their only user (`thoughts_dao.dart`). They cost two subqueries per thought on every list read. `currentRating` stays: the rescore dialog starts from it and the detail shows it. See proposal.md.

## Goals / Non-Goals

**Goals:** remove the two unused fields and their SQL.

**Non-Goals:** any change to stored data, `ratingHistoryProvider`, or `currentRating`.

## Decisions

- **Remove the fields and the `first_rating` and `rating_count` subqueries** from `_summarySql`, the constructor and `_toSummary`; update the class comment ("its first and current belief ratings" becomes "its current belief rating"). Alternative: keep them for later use: rejected, it is dead code and extra query cost.
- **Tests.** `thoughts_dao_test.dart` drops its three `firstRating` and `ratingCount` expectations (keeping the `currentRating` ones); `belief_rating_card_test.dart` and `picker_order_test.dart` drop the two constructor arguments.
- No behavior changes, so no new scenario; the existing list and detail tests cover `currentRating`.

## Risks / Trade-offs

- [A hidden reader of the fields] → the compiler finds every use; `flutter analyze` must stay clean.

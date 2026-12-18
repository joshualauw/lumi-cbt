---
status: done
depends_on: []
---

# Design

## Context

Summary today holds Mood only (`lib/features/summary/`). A thought's belief ratings and exposures are already streamed per thought by `ratingHistoryProvider(id)` (`BeliefRating`, newest first, `createdAt` in epoch ms) and `exposuresForThoughtProvider(id)` (`Exposure`, one per `day` key `YYYY-MM-DD`). The thought list is `thoughtsProvider`, and `applyThoughtListQuery(sort: ThoughtSort.priorityHighest)` already orders High, Medium, Low, then no Priority, newest first. See `proposal.md` and `specs/thought-summary/spec.md` for behavior.

## Goals / Non-Goals

**Goals:**
- State for the selected summary type, the chosen thought and a way to move the shared month to any month.
- Pure functions that turn one thought's ratings and exposures into a month: per-day Belief values, per-day Exposure scores, band and bucket counts, averages, and the month of latest activity.
- One live provider per (thought, month).
- `showThoughtInSummary` helper for T003.

**Non-Goals:**
- Any widget or screen change (T002, T003).
- Drift schema, DAO or Backup changes.

## Decisions

1. **State**: `SummaryType { mood, thoughts }` with `selectedSummaryTypeProvider` (Notifier, default `mood`), and `selectedSummaryThoughtIdProvider` (Notifier of `int?`, default null). `chosenSummaryThoughtProvider` derives the thought: the one with that id if it still exists, else the first in Priority order, else none. A deleted thought therefore falls back without any write to state. Alternative: clearing the id on delete from the delete flow; rejected, because deletes also arrive through Backup import and Delete everything.
2. **Ordering reuses `applyThoughtListQuery`** with an empty query and `priorityHighest`; no second sort to keep in step with the list.
3. **Month stepping**: add `goTo(SummaryMonth)` to `SelectedSummaryMonthNotifier` (used by "latest activity" and by the thought-detail link). The existing `nextMonth` guard stays; `goTo` never goes past the current month.
4. **Month data is built in memory from the thought's full streams.** `buildThoughtMonthSummary({month, ratings, exposures})` filters by local day. One person's thought has a handful of rows, and the latest-activity month needs the all-time rows anyway. Alternative: range DAO queries like `watchRange` for Diary; rejected, it adds DAO surface and a second query for latest activity.
5. **Belief day value**: group ratings by `dayKey(DateTime.fromMillisecondsSinceEpoch(createdAt))` (local), keep the latest by `createdAt` then `id`; a legacy `0` becomes `1`, as the Rescore dialog does. The month's cards count these day values, not every rating, so heatmap and cards always agree.
6. **Exposure buckets** live in `summary/logic/exposure_bucket.dart`: `ExposureBucket { veryRough, rough, mixed, good, great }` with `label`, `rangeHint` (`0–2`, `3–4`, `5–6`, `7–8`, `9–10`) and `fromScore(int)`. Belief bands reuse `BeliefBand` and `beliefBandOf` from `thoughts/logic/belief_band.dart`; Summary imports it rather than duplicating the cut points.
7. **Result model** `ThoughtMonthSummary`: `beliefDays` and `exposureDays` (`List<int?>`, length `daysInMonth`), `beliefBandCounts`, `exposureBucketCounts`, `beliefAverage`, `exposureAverage` (`double?`, unrounded), `hasBelief`, `hasExposure`, and `latestActivity` (`SummaryMonth?`, over all rows, not only the month). `hasAnyData` is `hasBelief || hasExposure`.
8. **Provider**: `thoughtMonthSummaryProvider` as `Provider.family<AsyncValue<ThoughtMonthSummary>, ({int thoughtId, SummaryMonth month})>` combining the two streams, with the same loading and error handling as `monthMoodSummaryProvider`.
9. **`showThoughtInSummary(WidgetRef ref, int thoughtId)`** in `summary_providers.dart` sets the type to `thoughts`, the chosen thought to `thoughtId` and the month to the current month (`goTo(SummaryMonth.fromDate(today))`). Navigation itself stays in T003. No cross-cutting deviations for `ARCHITECTURE.md`.

## Risks / Trade-offs

- [Local-day grouping near midnight or a time-zone change could move a rating to another day] → use the phone's local date at read time, the same rule Diary uses for day keys; documented in tests with a 23:59 and a 00:01 rating.
- [Counting by day hides a second rescore on the same day] → accepted: the day's last rating is the one that stands; the spec says so (TS-019, TS-031).
- [Full per-thought streams re-run on any rating or exposure write of that thought] → data per thought is tiny; no mitigation needed.

# Tasks

Scenario codes come from the `thought-list` spec and the TL-001 / TL-011 wording in this change's delta (`specs/thought-list/spec.md`). Nothing is committed unless the user asks.

## 1. Date and time format

- [x] 1.1 [feat] In `lib/features/thoughts/logic/thought_date.dart` replace `formatShortDate` and `formatFullDate` with `formatThoughtDate`, giving `DD/MM/YYYY HH:mm` (zero-padded, 24-hour, local time), and switch the row and the detail to it; verify `flutter analyze` passes
- [x] 1.2 [test] Rewrite `test/features/thoughts/logic/thought_date_test.dart` for the one format: zero padding, a day above 12 (so DD/MM is unambiguous), the year boundary, midnight and 23:59; verify tests pass (covers TL-001, the date part)

## 2. Thought card

- [x] 2.1 [feat] Rebuild `ThoughtRow` in `lib/features/thoughts/widgets/thought_row.dart`: the anxious thought (two lines, ellipsis), the rating line tight under it (a small icon and "Belief rating: X/10"), a small gap, then the date and time; remove the situation line and the circular badge; update the semantics label to "{thought}. Belief rating {N} out of 10. {date and time}."; verify `flutter analyze` passes
- [x] 2.2 [test] Update `test/features/thoughts/screens/thoughts_list_test.dart`: a row shows the anxious thought, "Belief rating: N/10" and the date and time (covers TL-001), the later thought is listed first (covers TL-002), long text is cut to two lines (covers TL-003), a thought with two ratings shows the latest in the same text (covers TL-004); verify tests pass
- [x] 2.3 [test] Extend it: the situation text is not on the row but is on the detail (covers TL-011, TL-009), and the vertical gap between the rating line and the date is larger than the gap between the thought and the rating line; verify tests pass
- [x] 2.4 [test] Update `test/features/thoughts/screens/thought_detail_test.dart` so the captured value expects the new format (for example "06/12/2026 12:00"); verify tests pass (covers TL-009)

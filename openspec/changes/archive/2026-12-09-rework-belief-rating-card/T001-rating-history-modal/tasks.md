# Tasks

## 1. Band and colors

- [x] 1.1 [feat] Add `BeliefBand` and `beliefBandOf` (0 to 3 low, 4 to 6 medium, 7 to 10 high, out-of-range values clamped to the nearest band); verify with unit tests
- [x] 1.2 [test] Cover the band rule: every rating from 0 to 10 lands in the right band, the edges 3, 4, 6, 7 and 10, and out-of-range values (covers TD-020, TD-021, TD-022)
- [x] 1.3 [refactor] Rework `lib/theme/belief_colors.dart` to one muted ring color per band (dusty blue-teal, sage green, dusty rose), dropping the circle fill and border and the card background, and make `beliefRingColorFor` return the ring color; verify `flutter analyze` is clean
- [x] 1.4 [test] Rework the token tests: the three ring colors are distinct, the hues read as blue-teal, green and dusty rose, none is saturated, and each has at least 3:1 contrast against the theme's surface (covers TD-020, TD-021, TD-022, TD-023)

## 2. The history sheet

- [x] 2.1 [refactor] Make the timeline circles plain: the outline color for the border, the surface color for the fill, the rating in dark text, with no use of the band function or the ring colors; keep the title, the order, the dates, the arrows and the live updates; verify by opening it for a thought with ratings in different bands
- [x] 2.2 [test] Rework the sheet tests: title, latest on top, row content with the date, an arrow between each pair of circles, one rating shows no arrow, tap outside, swipe down and back each close it, a rating added while it is open appears on top, and the circles for a low and a high rating look the same with no band color (covers TD-026, TD-027, TD-028, TD-029, TD-030, TD-031, TD-032, TD-039)

---
status: done
depends_on: []
---

# Design

## Context

The Exposures section lives in `lib/features/exposures/widgets/thought_exposures_section.dart`; the exposures feature has `logic/`, `providers/` and `widgets/` folders. ARCHITECTURE.md says shared holds only what two or more features use, takes no third-party UI package, and asks for 48dp touch targets. Flutter has no ready page-dots widget (its `TabPageSelector` needs a tab controller, shows every dot and is not tappable). See proposal.md and the spec `exposure-history` (EH-023 to EH-033).

## Goals / Non-Goals

**Goals:**
- One pure rule for which dots show and which are small, and one small dots widget built on it.

**Non-Goals:**
- No pager and no change to the section; that is T002.
- No counter text and no animation of the dots.

## Decisions

- **Index order.** Dots are numbered from the oldest, 0, to the newest, `total - 1`, the same order they are drawn and the pages are laid out (EH-031).
- **The rule** is a plain class in `logic/dot_window.dart`: `DotWindow.of(total, current, {maxDots = 7})` with `start`, `count`, `smallFirst` and `smallLast`. With `total <= maxDots` it is `start 0`, `count total`, nothing small (EH-024, EH-025). Otherwise `start = clamp(current - maxDots ~/ 2, 0, total - maxDots)`, so the current dot sits in the middle until an end is reached, `smallFirst = start > 0` and `smallLast = start + count < total` (EH-026 to EH-029). Checked by hand: 12 exposures, the sixth from the oldest (`current 5`) gives `start 2`, the current in the middle, both ends small; the newest (`11`) gives `start 5`, only the left end small.
- **The widget** `WindowedDots` in `widgets/windowed_dots.dart` takes `total`, `current` and `onSelected(int index)`. It draws nothing for `total <= 1` (EH-030). Each visible dot is a fixed slot, 40 wide and 48 high, holding a centered circle: 8 across in the outline colour, 10 across in the primary colour for the current one, 5 across for a small edge dot. The row is centered, at most 7 x 40 = 280 wide. The whole row is `ExcludeSemantics` (EH-023): the cards say where they are, and a screen reader user moves by swiping.
- **Tap target deviates from ARCHITECTURE.md**: 48 high but 40 wide, not 48 x 48 (EH-033). Seven 48-wide targets are 336, which does not fit the 328 a 360-wide phone leaves between the gutters, and a smaller window would break the agreed 7. The slots do not overlap and the height is the project's usual "at least 48 high". Recorded for archive; the deviation is phrased without the feature name.
- **Tapping** a slot calls `onSelected` with the exposure index it stands for, a small dot included (EH-031, EH-032); the widget keeps no state, so the pager owns what is current and the window follows it (EH-029).
- **No animation** of dot sizes or window movement: the pager's own slide is the motion, and instant dots avoid timing in tests.
- **Why not a package** such as `smooth_page_indicator`: ARCHITECTURE.md takes no third-party UI package, and the dots are about fifty lines.

## Risks / Trade-offs

- [40-wide targets are narrower than 48] → The height is 48, the slots abut, and the dots are a shortcut: swiping always works.
- [Small edge dots are about 5 across and look like they could be missed] → They stay tappable through their 40 x 48 slot, and EH-032 covers them.

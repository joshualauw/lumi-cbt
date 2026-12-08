---
status: done
depends_on: [T001]
---

# Design

## Context

`RatingPicker` (in `features/thoughts/widgets`) is a 0 to 10 `Slider` with an "unset" look used only by capture. The card menu's Rescore item calls an empty `onRescore`. T001 provides `addRating`. Behavior is in the `rescore` spec and TL-025.

## Goals / Non-Goals

**Goals:**
- An old-value marker on the shared slider, drawn on the track.
- One rescore dialog that any screen can open, with no knowledge of navigation.
- The card menu's Rescore opening it.

**Non-Goals:**
- No detail page (T003) and no Detective sheet change (T004).
- No change to how capture looks.

## Decisions

- **Marker.** `RatingPicker` gains an optional `previousValue`. When set, the slider uses a small `SliderTrackShape` subclass of `RoundedRectSliderTrackShape` that paints a dot at `previousValue`'s position after the track, in the scheme's `tertiary` color, so it never drifts from the track at any width. Below the 0 and 10 labels it adds "Last rating: N", which is also what a screen reader hears. Alternative: a widget stacked over the slider; rejected because the track's inset depends on the thumb size and would need copying.
- **Dialog.** `showRescoreDialog(BuildContext context, {required ThoughtSummary thought})` returns `Future<bool>`, true only after a save. It shows a `_RescoreDialog` (a `ConsumerStatefulWidget`, so it reads the DAO itself): title "Rescore", the anxious thought, "How strongly do you believe it now?", `RatingPicker(value: current, previousValue: thought.currentRating)`, Cancel and Save. Save is `null` (disabled) while the value equals `thought.currentRating`. Save calls `addRating` and pops `true`; Cancel and dismissing pop `false`.
- **Callers decide what happens next.** The dialog never navigates. The card menu ignores the result: the list's stream shows the new rating by itself.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [A painted dot is not testable by finding a widget] → tests check that the custom track shape is in place with the right value and that the "Last rating" text is shown; drawing is left to Flutter.
- [The dialog may outlive its thought if the thought is deleted meanwhile] → only the card menu, the detail and the sheet open it, all for an existing thought; Save checks `mounted` before popping.

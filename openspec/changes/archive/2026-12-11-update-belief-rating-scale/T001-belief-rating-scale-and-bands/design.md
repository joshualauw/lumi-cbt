---
status: done
depends_on: []
---

# Design

## Context

See `proposal.md` for motivation and `specs/thought-detail/spec.md`, `specs/thought-list/spec.md`, `specs/thought-capture/spec.md`, and `specs/rescore/spec.md` for behavioral requirements.

Belief bands live in `lib/features/thoughts/logic/belief_band.dart` and colors in `lib/theme/belief_colors.dart` (mapped by `belief_band_colors.dart`). Both `ThoughtForm` (Capture), `RescoreDialog`, and `ExposureDialog` share `RatingPicker` (`lib/features/thoughts/widgets/rating_picker.dart`). Theme guard tests in `test/theme/` enforce `>= 3:1` contrast on light and dark surfaces, saturation `< 0.5`, and exact sync between `lib/theme/belief_colors.dart` and `openspec/schemas/lumi/templates/mockup.html`.

## Goals / Non-Goals

**Goals:**
- Update `beliefBandOf(int rating)` to `<= 4` -> `low` (`Comfortable`), `<= 7` -> `medium` (`Manageable`), `>= 8` -> `high` (`Unapproachable`), and expose `BeliefBand.label`.
- Update `lib/theme/belief_colors.dart` and `openspec/schemas/lumi/templates/mockup.html` to muted green (`#669858`), muted yellow/ochre (`#99843B`), and muted red (`#B5544B`) — all with saturation `< 0.5` and `>= 3:1` contrast in light and dark themes.
- Update `BeliefRatingCard` header so the band name (`Comfortable` / `Manageable` / `Unapproachable`) sits beside `"Belief rating"` in the gauge's color, keeping `"How strongly you believe it now"` below it.
- Display the full-size (`60dp`) `BeliefGauge` in its own left column on `ThoughtRow` cards in the Thoughts list, colored by the new bands and updating on rescore.
- Support `minValue` (default `0`, `1` for belief ratings) and `showBeliefBand` (default `false`, `true` for Capture & Rescore) on `RatingPicker`, showing `<N> · <Band>` in the band color directly above `"Last rating: N"` and tinting the active track/thumb when set.
- Keep `ExposureDialog` (`0–10`) completely unchanged.

**Non-Goals:**
- Do not change Exposure scores or Exposure dialogs (`0–10` stays untouched).
- Do not migrate or reject legacy `0` belief ratings in SQLite or backups (a legacy `0` displays as `Comfortable` green and clamps to `1` if opened in Rescore).

## Decisions

1. **Muted traffic-light colors passing contrast and saturation guards**
   - **Decision:**
     - `beliefLowRingColor` (`1–4`, Comfortable): `Color(0xFF669858)` (sage green, hue ~107°, S ~0.27)
     - `beliefMediumRingColor` (`5–7`, Manageable): `Color(0xFF99843B)` (muted ochre yellow, hue ~47°, S ~0.44)
     - `beliefHighRingColor` (`8–10`, Unapproachable): `Color(0xFFB5544B)` (muted terracotta red, hue ~5°, S ~0.42)
   - **Rationale:** Intuitively communicates severity while staying calm, matte, saturation `< 0.5`, and `>= 3:1` contrast on both light and dark card surfaces.

2. **`BeliefRatingCard` header layout**
   - **Decision:** Use a `Wrap` (with `Spacing.sm` horizontal spacing, `crossAxisAlignment: WrapCrossAlignment.center`) inside the `Expanded` column beside `BeliefGauge`: `"Belief rating"` (`titleMedium`) followed directly by the band label (`titleSmall`, `FontWeight.w600`, colored with `beliefBandColor(band)`), with `"How strongly you believe it now"` (`bodyMedium`, `onSurfaceVariant`) directly below it (`Spacing.xs` gap).
   - **Rationale:** Keeps the label right beside `"Belief rating"` on standard text scales, wraps gracefully on large accessibility text scales, and preserves the guiding subtitle.

3. **Shared `RatingPicker` parameterization**
   - **Decision:** Add optional `minValue = 0` and `showBeliefBand = false` to `RatingPicker`, plus `PreviousValueTrackShape(min: minValue, ...)`. When `showBeliefBand` is true and `value != null`, render `'$chosen · ${band.label}'` in `beliefBandColor(band)` directly above `"Last rating: $previous"` (and tint the active slider track & thumb with `beliefBandColor(band)`).
   - **Rationale:** Cleanly separates belief ratings (`1–10` with bands) from exposures (`0–10` without bands) with zero widget duplication.

4. **Legacy `0` compatibility**
   - **Decision:** `beliefBandOf(0)` returns `BeliefBand.low` (`Comfortable`). In `RescoreDialog`, clamp initial slider value via `currentRating.clamp(1, 10)` while keeping `previousValue: currentRating` so the user can still rescore a legacy `0` thought to `1–10`.
   - **Rationale:** Prevents crashes on existing data or older backups without requiring a destructive DB migration.

5. **`ThoughtRow` left-column belief gauge**
   - **Decision:** Wrap the `ThoughtRow` content in a `Row` (`crossAxisAlignment: CrossAxisAlignment.center`) with `BeliefGauge(rating: thought.currentRating)` (`BeliefGauge.size = 60dp`, the exact same full-size widget as `BeliefRatingCard`) on the left, followed by `Spacing.lg` (`16dp`) gap and the `Expanded` text column (situation, anxious thought, date). Include `'Belief rating ${thought.currentRating} out of 10, ${band.label}.'` in `ThoughtRow`'s semantic label and wrap `BeliefGauge` in `ExcludeSemantics`.
   - **Rationale:** Gives the gauge visual weight that earns its own column on the Thoughts list without duplicating gauge painting code or adding visual clutter like `/10` or trend arrows.

6. **ARCHITECTURE.md alignment**
   - No deviations from `ARCHITECTURE.md`.

## Risks / Trade-offs

- **[Theme guard test sync]** -> Update `openspec/schemas/lumi/templates/mockup.html` `--m-belief-*` tokens alongside `lib/theme/belief_colors.dart` so `test/theme/mockup_tokens_test.dart` passes.
- **[Existing thought tests expecting `0–10` or old subtitle]** -> Update `test/features/thoughts/` and `test/theme/belief_colors_test.dart` to match the new `1–10` range, hues, and `BeliefRatingCard` header.

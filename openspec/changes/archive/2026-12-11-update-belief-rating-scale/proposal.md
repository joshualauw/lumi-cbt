# Proposal

## Why

Completely unbelieving an anxious thought (`0`) feels unrealistic in practice, and the current belief-ring color scheme (blue-teal for `0–3`, sage green in the middle `4–6`, dusty rose for `7–10`) does not communicate severity intuitively. Moving belief ratings to a `1–10` scale with muted traffic-light bands (`1–4` green `Comfortable`, `5–7` yellow `Manageable`, `8–10` red `Unapproachable`) and surfacing the band label directly in the card and slider makes every rating immediately meaningful.

## What Changes

- **Belief rating scale (`1–10`):**
  - Change Capture and Rescore belief sliders from `0–10` to **`1–10`** (whole numbers), with end labels `1 = comfortable` and `10 = unapproachable`.
  - Keep existing stored/backup `0` ratings readable (treated as `Comfortable` green, clamped to `1` if opened in Rescore) so older data and backups never break.
- **New muted traffic-light bands & colors:**
  - `1–4` (and legacy `0`): muted **green** — **`Comfortable`**
  - `5–7`: muted **yellow** — **`Manageable`**
  - `8–10`: muted **red** — **`Unapproachable`**
- **Thought detail `BeliefRatingCard`:**
  - Show the band label (`Comfortable`, `Manageable`, or `Unapproachable`) **beside `"Belief rating"`** in the same color as the gauge ring, keeping `"How strongly you believe it now"` directly below it.
- **Thoughts list `ThoughtRow`:**
  - Show the full-size (`60dp`) belief gauge ring in its own left column on every thought card, colored by the new bands and updating immediately when rescored from the card menu.
- **Capture & Rescore `RatingPicker`:**
  - Show the chosen score and band label (`N · Comfortable` / `Manageable` / `Unapproachable`, colored to match the band) directly **above** `"Last rating: N"` (when rescoring), and tint the active slider track/thumb with the band color once set.
- **Theme tokens & template:**
  - Update `lib/theme/belief_colors.dart`, `openspec/schemas/lumi/templates/mockup.html`, and `test/theme/belief_colors_test.dart` to match the new muted green / yellow / red palette (>= 3:1 contrast in both light and dark themes, saturation < 0.5).

## Capabilities

### New Capabilities

*(none)*

### Modified Capabilities

- `thought-detail`: Update belief rating card header to display the colored band label beside `"Belief rating"` (keeping `"How strongly you believe it now"` below it), and update ring band ranges and colors to `1–4` green (`Comfortable`), `5–7` yellow (`Manageable`), and `8–10` red (`Unapproachable`).
- `thought-list`: Show the full-size (`60dp`) belief gauge ring in its own left column on each thought card, colored by the new bands and updating on rescore.
- `thought-capture`: Change belief rating capture slider from `0–10` to `1–10` with live band label feedback.
- `rescore`: Change rescore slider from `0–10` to `1–10` with live band label shown above `"Last rating: N"`.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | `belief-rating-scale-and-bands` | — | Update belief bands (`1–4` / `5–7` / `8–10`), muted green/yellow/red colors, `BeliefRatingCard` header, `ThoughtRow` left-column belief gauge, `RatingPicker` (`1–10` + live band above `Last rating`), mockup template tokens, and tests. |

## Impact

- **Users affected (GLOSSARY.md):** Me (the user), Therapist.
- **Features affected (GLOSSARY.md):** Thought capture, Rescore, Thoughts list, Thoughts detail.
- **Code affected:**
  - `lib/theme/belief_colors.dart`, `openspec/schemas/lumi/templates/mockup.html`
  - `lib/features/thoughts/logic/belief_band.dart`
  - `lib/features/thoughts/widgets/belief_rating_card.dart`, `thought_row.dart`, `rating_picker.dart`, `rescore_dialog.dart`, `thought_form.dart`
  - `test/theme/belief_colors_test.dart`, `test/features/thoughts/**`
- **Out of scope:** Changing Exposure scores (Exposures remain `0–10`), migrating/rewriting historical `0` belief ratings in SQLite, or changing backup format validation (legacy `0` remains valid on import).
- **Foundation docs:**
  - `GLOSSARY.md`: **Yes** — update `Belief rating` and `Thought capture` from `0 to 10` to `1 to 10` via `/domain-expert` after archive.
  - `ARCHITECTURE.md`: **No** — no library, folder rule, storage, or architectural change.
- **UI / Mockup:** **Yes** — `mockup.html` is expected, showing the updated `BeliefRatingCard` across all three bands (`Comfortable`, `Manageable`, `Unapproachable`), the `1–10` Rescore/Capture slider with the live band readout above `"Last rating: N"`, and the Thoughts list cards with the `60dp` belief gauge in its own left column.

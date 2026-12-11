# Proposal

## Why

The full-width `Divider` lines inside the Diary's `Daily basics` and `Exposures` outlined cards compete with the card outline and give the cards a harsh spreadsheet-grid look. Replacing those horizontal dividers with borderless Material 3 tonal sub-tiles makes each row and its optional note read as one calm, cohesive block.

## What Changes

- Replace the horizontal `Divider` separators in `DailyBasicsCard` with borderless tonal sub-tiles (`colorScheme.surfaceContainerLow`, 12px radius, `Spacing.sm` vertical gap) for Sleep, Movement, and Eating.
- Replace the horizontal `Divider` separators in `ExposuresCard` with the same borderless tonal sub-tiles (`colorScheme.surfaceContainerLow`, 12px radius, `Spacing.sm` vertical gap), placing each row's `n/10` score badge on a top header row beside the ellipsis menu so the situation, anxious thought, and note get full width.
- Make each exposure sub-tile tappable to navigate to that thought's detail screen (`/thoughts/<id>`), with Back returning to the Diary.

## Capabilities

### New Capabilities

### Modified Capabilities
- `daily-basics`: Display logged Sleep, Movement, and Eating rows inside the Daily basics card as borderless tonal sub-tiles with no horizontal dividers.
- `exposures`: Display exposure rows inside the Exposures card as tappable borderless tonal sub-tiles with the `n/10` score badge at the top beside the ellipsis and no horizontal dividers; tapping a row opens that thought's detail screen.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | diary-tonal-subtiles | — | Replace `Divider` separators in `DailyBasicsCard` and `ExposuresCard` with borderless tonal sub-tiles and add widget tests |

## Impact

- **Users & features (GLOSSARY.md):** Affects **Me (the user)** on the **Diary** screen (**Daily basics** and **Exposures**).
- **Out of scope:** Changing card content, empty states, form screens, touch targets, semantics, or dividers outside the Diary's Daily basics and Exposures cards.
- **Code:** `lib/features/diary/widgets/daily_basics_card.dart`, `lib/features/exposures/widgets/exposures_card.dart`, and their existing widget tests.
- **Foundation docs:** Neither `GLOSSARY.md` nor `ARCHITECTURE.md` will change (visual polish only; no new domain term, library, or architectural rule).
- **UI:** Yes — a Flutter-rendered `mockup.html` board is expected.

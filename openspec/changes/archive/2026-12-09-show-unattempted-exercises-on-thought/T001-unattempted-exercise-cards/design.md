---
status: done
depends_on: []
---

# Design

## Context

`thoughtExercisesProvider` loops `exerciseCatalog` and keeps only exercises with a record, and `ThoughtExercisesSection` returns an empty widget for an empty list. `ThoughtExerciseCard` always draws the header, `m/n done` and the part lines from a non-null `Doneness`. Its only consumer is the section. The exercise form route is the same whether or not a record exists, and a form with no record opens empty. See proposal.md - Why, and the mockup for the look.

## Goals / Non-Goals

**Goals:**
- Every catalog exercise has a card; a record-less one reads "Not yet attempted" with a muted icon and no parts, as in the mockup.
- A record saved with nothing filled stays `0/n done`.

**Non-Goals:**
- No change to forms, the saved sheet, the picker or the data layer.
- No reordering by state.

## Decisions

- **Provider**: `ThoughtExercise.doneness` becomes `Doneness?`. The provider emits one entry per `exerciseCatalog` item, in catalog order, with `doneness` null when `records[exercise.key]` is null. Rationale: null encodes the glossary's "an exercise with no record has no doneness" directly, so no `0/n` can be confused with it. Alternative: a separate "attempted" flag next to a zero `Doneness`; rejected because it would let the two states drift apart.
- **Section**: drops the empty-list early return. While loading or on error it still renders nothing, so the title does not flash and the page does not fail. A thought with no records shows the title and four unattempted cards (TD-043).
- **Card**: `doneness` becomes nullable. When null, the header line holds only the muted icon circle and the name, and "Not yet attempted" is a single row below it in the part-lines position (left-aligned under the name, 28 high) in `bodyMedium` and `onSurfaceVariant`, so the card is about 112 high. Same outlined card and 48-high minimum. Rationale: the status reads like the part lines of the other cards, and the header stays uncluttered. Alternative: status inline on the header line, rejected as cramped next to long names.
- **Muted icon**: the circle uses `surfaceContainerHigh` with the glyph in `outline`-toned `onSurfaceVariant`, instead of `primaryContainer` / `onPrimaryContainer` (TD-064). The icon is decorative; state is carried by the text, so contrast of the glyph is not relied on. Name and status text stay at 4.5:1.
- **Semantics**: a null doneness reads `<name>, not yet attempted` as one button (TD-065); the rest is unchanged. The part-line semantics are not built because no lines are.
- **Navigation**: unchanged. `context.push(exercise.formRoute(thoughtId))` works for both states; deleting the record from the form pops back and the stream re-emits the exercise with null doneness (TD-059).
- **No deviation from ARCHITECTURE.md.** GLOSSARY.md is unchanged: "Not yet attempted" is a label, and Doneness already defines the no-record case.

## Risks / Trade-offs

- [Four cards on a fresh thought make the detail long] → Each is about 112 high (a fresh thought shows about 500 in total); reordering is out of scope.
- [Muted icon could look disabled and discourage tapping] → The text says "Not yet attempted", the whole card is still a button, and the ripple and semantics are unchanged.
- [Existing tests assume a record-less exercise is absent] → Updated in the same ticket (TD-041, TD-043).

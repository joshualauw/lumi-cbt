---
status: done
depends_on: []
---

# Design

## Context

After the last change, `thoughtExercisesProvider` returns every catalog exercise with a nullable `Doneness`, `ThoughtExercisesSection` renders one `ThoughtExerciseCard` per entry, and the card has a no-record variant (muted icon, "Not yet attempted" under the name). The detail screen shows only `ThoughtExercisesSection(thoughtId)`. No expandable widget exists in `lib/`. See proposal.md - Why, and the mockup for the look.

## Goals / Non-Goals

**Goals:**
- Exercises section lists only exercises with a record; a new collapsed section at the bottom lists the rest as lean rows, as in the mockup.
- Remove the no-record variant from the card.

**Non-Goals:**
- No change to the provider, the data layer, forms, the saved sheet or the picker.
- No remembered expanded state.

## Decisions

- **Provider unchanged**: it still returns every exercise with null doneness for no record. The section splits it into `attempted` (doneness not null) and `notYet` (null), both keeping catalog order. Rationale: the data is already right and the split is a one-line filter in the widget; reverting the provider would only move the same filter into the data layer.
- **Section**: `ThoughtExercisesSection` stays the single entry the detail screen uses. It renders nothing while loading or on error. Otherwise it renders the Exercises title and cards when `attempted` is not empty, then the Not yet attempted section when `notYet` is not empty. The detail screen needs no change.
- **Collapsible**: a new `not_yet_attempted_section.dart` in `thought_exercises/`: a `StatefulWidget` holding one `_open` flag (false at first, never stored, so a reopened detail starts collapsed, TD-073). The header is an `InkWell` of at least 48 high with the title `Not yet attempted (n)` and an expand icon, wrapped in `Semantics(button: true)` labelled `Not yet attempted, n exercises, collapsed|expanded` (TD-076, TD-077). Alternative: `ExpansionTile`, rejected because its announcement and the exact spoken label would have to be verified and overridden anyway.
- **Row**: a new `not_yet_attempted_row.dart`: a muted 32px icon circle (`surfaceContainerHigh`, toned glyph, as the old unattempted card used) and the name in `bodyLarge`, as one 48-high button that calls `context.push(exercise.formRoute(thoughtId))`, labelled `<name>, not yet attempted` (TD-078, TD-079, TD-080). No count, no parts.
- **Card**: `ThoughtExerciseCard.doneness` goes back to non-null `Doneness`, and the no-record branches (muted avatar, "Not yet attempted" line, null semantics label) are deleted. Rationale: the card should only ever draw a record.
- **Moving between sections**: both sections come from the same stream, so saving or deleting a record moves an exercise between them with no extra code (TD-059, TD-061).
- **No deviation from ARCHITECTURE.md.** The folder `thought_exercises/` grows from 2 to 4 files, under the "about 8" line. GLOSSARY.md is unchanged.

## Risks / Trade-offs

- [The open flag is lost if the section is rebuilt away, for example while data reloads] → The section is built from the stream value and keeps its place in the tree while the detail is open; a dedicated test opens it, saves an exercise and checks it stays open.
- [Reversing the last change leaves its tests and spec lines to rewrite] → The tasks update the section, card, provider and detail tests together.
- [A collapsed section hides what is left to do] → The count in the title shows how many remain.

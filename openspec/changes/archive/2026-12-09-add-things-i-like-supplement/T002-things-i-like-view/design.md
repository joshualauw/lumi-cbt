---
status: done
depends_on: [T001]
---

# Design

## Context

`supplementCatalog` holds the Coping kit. `SupplementInfo` gives the card, the always-shown intro and the open route. `supplement_items` rows are read by `SupplementItemsDao.watchItems(supplement)`, newest first. `CopingKitScreen` shows how a supplement screen handles loading, the empty message and a list. `IntroPage` and `CatalogCard` are shared. See proposal.md, the specs `things-i-like` and `supplement-list`, and the mockup frames "Supplements list", "Things I like about myself intro", "Things I like with lines" and "Things I like, nothing written".

## Goals / Non-Goals

**Goals:**
- The second supplement's card and intro, and a read-only numbered view of its lines with the counter and the empty message.

**Non-Goals:**
- No writing yet: the pencil and Start writing arrive with the edit screen in T003.

## Decisions

- **Key and name**: `SupplementKeys.thingsILike = 'things_i_like'`. The supplement is called "Things I like about myself" (the glossary's "25 things I like about myself" with the number dropped), because the app bar title has to fit one line next to the back arrow, and the limit of ten lives in the hint "Up to 10 things you like about yourself" and the intro text. Icon `Icons.favorite_border`. Slug `things-i-like`.
- **Catalog**: `thingsILikeSupplement` is added after the Coping kit in `supplementCatalog`, with `about` "Write down up to ten things you like about yourself, one on each line. Read them back whenever you need a reminder, and change them whenever you like." and `holds` "Up to 10 lines, each one thing you like about yourself". The router already registers intro and open routes per entry.
- **Oldest first**: `watchItems` gets `newestFirst` (default true, so the Coping kit is unchanged); false orders by `created_at ASC, id ASC`. `thingsILikeProvider` watches the supplement oldest first. Rationale: a numbered list reads in the order it was written, and saving writes the rows in that order (T003).
- **View screen**: `ThingsILikeScreen` (a `ConsumerWidget`) titled "Things I like" with a back arrow. While loading it shows nothing. With no items it shows the centered message "You have not written any yet. Write the first thing you like about yourself." With items it shows "n of 10" and then `max(10, n)` rows (so more than ten stored lines are all shown, TI-022): a muted number column 24 wide with a 4 gap to the text in `bodyLarge`, in full with no `maxLines`; a row not written shows only its number. Rows have 8 of vertical padding and a minimum height of 40, which is tighter than a list tile on purpose: they are read only, so they need no 48 touch target (TI-006). Each row is one `Semantics` node, "<n>, <text>" or "<n>, not written".
- **Constant**: `thingsILikeMax = 10` in `logic/things_i_like.dart`.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [Ten rows of numbers make a mostly empty page for a new list] → That is the chosen look; the empty message replaces them when nothing is written.
- [The view and the later edit screen share the order rule] → Both read oldest first through the same provider.

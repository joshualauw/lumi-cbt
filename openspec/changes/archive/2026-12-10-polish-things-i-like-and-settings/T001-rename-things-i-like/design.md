---
status: done
depends_on: []
---

# Design

## Context

The name lives in `supplement_catalog.dart` (`name: 'Things I like about myself'`, which the card, the intro page and the Supplements list read), in the two screens under `lib/features/supplements/screens/` (`Text('Things I like')` as the app bar title, the tooltip `Edit things I like`, the edit screen title `Edit things I like`, and the edit form's `LineListField` heading `Things I like about myself`), and in comments and tests. The storage key `SupplementKeys.thingsILike` is `things_i_like`. See proposal.md and the specs `things-i-like`, `supplement-list`, `data-backup` and `delete-everything`.

## Goals / Non-Goals

**Goals:**
- One name, "Things I like about me", on every screen, in every accessible name, and in the specs.

**Non-Goals:**
- No change to the storage key, the route slug, the file or class names, or the capability folder.
- No change to the card hint, the intro's "about" text or the empty message: they are sentences to the user and say "yourself".

## Decisions

- **One source for the name.** The list card, the intro page and the view screen's app bar title all read `thingsILikeSupplement.name`, so they cannot drift apart again. The edit screen title and the pencil tooltip are the fixed text "Edit things I like about me", because a lower-cased derived string would be harder to find and to test.
- **A wrapping app bar title** (TI-030, TI-032). `AppBar` shows its title on one line with an ellipsis, so the two Things I like screens use a small helper, `wrappingTitleAppBar(context, title, actions)`, in `lib/features/supplements/widgets/`. It sets the title `Text` to `maxLines: 2` and `softWrap: true` and the app bar's `toolbarHeight` to the usual 56 at the normal text size and, above it, to `max(56, 2 * 28 * textScale + 2)`, so a second line at large text is not clipped or pressed against the edge. At the normal text size, "Things I like about me" (22 characters, about 230 wide against about 256 free beside the back arrow and the pencil) fits on one line and the bar stays 56 high. The helper stays in the supplements feature, because only these two screens use it.
- **The edit form heading** (`LineListField.title`) becomes the same name, and the Supplements card name follows the constant.
- **Specs and tests** change wording only; no scenario is added or dropped by this ticket except TI-030 and TI-032, which test the wrapping and the edit title.
- **No deviation from ARCHITECTURE.md.**

## Risks / Trade-offs

- [The title could wrap on a narrow phone at the default size] → That is the point of the wrap: it shows two lines instead of cutting the name, and the app bar grows only when the text is large.
- [A search for the old name finds leftovers] → The apply step ends with `grep -ri "about myself" lib test` returning only the card hint and sentences that say "yourself".

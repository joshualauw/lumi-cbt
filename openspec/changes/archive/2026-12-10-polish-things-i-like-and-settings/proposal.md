# Proposal

## Why

The supplement is named "Things I like about myself" on its card, but its own screen is titled just "Things I like", so the name changes as the user moves around. Its list is also plain: small numbers and body text in tight rows that leave most of the screen empty. And the Settings tiles use their own text styles, which look different from the Exercises and Supplements cards. This change makes the name consistent, gives the list some weight, and aligns the Settings text.

## What Changes

- **One full name, "Things I like about me", everywhere the user sees it.** The Supplements card, its intro page, the screen's app bar (which today says only "Things I like"), the edit screen ("Edit things I like about me"), the pencil's accessible name, the edit form's heading, and every spec and scenario that used either old form. The app bar title wraps to a second line when it does not fit.
- **Not renamed:** the storage key `things_i_like` (saved records point at it, and keys are never renamed), the route, file and class names, the `things-i-like` capability folder, the card hint "Up to 10 things you like about yourself", and the empty message "Write the first thing you like about yourself", which are sentences to the user.
- **A card for each written line.** On the Things I like about me screen, every written line is an outlined card like the Exercises and Supplements cards: its number in a tonal circle and its text beside it, shown in full. Lines not yet written are not shown at all; the "n of 10" counter says how many are written.
- **Settings tile text.** The Export data, Import data and Delete everything tiles use the title and hint styles of the Exercises and Supplements cards, and stay plain tiles with an icon. Delete everything keeps the error colour.

## Capabilities

### Modified Capabilities

- `things-i-like`: the full name in the title, edit title and pencil name; each written line as a card, with nothing shown for unwritten lines; the spoken labels written down.
- `supplement-list`: the card, intro and Open button use the new name.
- `data-backup`: the backup requirement and its round-trip scenario use the new name.
- `delete-everything`: the cleared scenario uses the new name.
- `settings`: the tiles' title and hint styles.

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | rename-things-i-like | — | The full name "Things I like about me" in the catalog, the app bar (wrapping), the edit title, the pencil name, the edit form heading, comments and tests |
| T002 | things-i-like-cards | T001 | Each written line as a card with its number in a tonal circle, and nothing shown for lines not yet written |
| T003 | settings-tile-text | — | The Storage tiles' title and hint in the card styles |

## Impact

- **Users and features** (GLOSSARY.md): Me; Supplements (Things I like about me) and Settings.
- **Out of scope**: renaming the storage key, route, files or classes, any change to the Coping kit, to what the supplement stores or to its backup format, the edit form's layout, the Settings screen's structure, and turning the Settings tiles into cards.
- **Code**: `lib/features/supplements/` (the catalog name, the two Things I like screens and a small wrapping app bar title), `lib/features/settings/widgets/storage_action_tile.dart`, and their tests under `test/`.
- **Data**: none. The storage key is unchanged, so saved lines and backups are untouched.
- **GLOSSARY.md**: will change at archive, through `/domain-expert`. It names "Things I like about myself" in the Features row for Supplements and in the starter supplements table; both become "Things I like about me".
- **ARCHITECTURE.md**: no change.
- **UI**: yes, so `mockup.html` is expected. It shows the screen with lines of many lengths (one word, medium, long, with the two-digit 10), with 6 written (and nothing below them), all 10, and 12 restored lines, the empty state, the app bar with the full title on one line and wrapped, the Supplements card, the intro page, the edit screen, and the Settings tiles, plus the previous, larger card size for comparison.

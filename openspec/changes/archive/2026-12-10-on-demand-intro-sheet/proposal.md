# Proposal

## Why

Every Exercises and Supplements card first opens an intro page, and the user has to press Start or Open to get on. The user has read them already, so each visit costs one extra step for nothing. This change makes the intro something the user asks for, from an info icon, instead of a step in the way.

## What Changes

- **Cards go straight to the work.** Tapping an Exercises card opens the thought picker, and tapping a Supplements card opens the supplement's own screen. The pushed intro pages, their Start and Open buttons and their routes go away.
- **An info (i) icon in the app bar** on the screens where the user works: the thought picker and the form of every exercise (Control check, Body feelings, Detective, Brace yourself), the Coping kit screen and the Things I like about me screen. It sits at the top right, to the left of any other action (the Delete icon on a form, the pencil on Things I like about me), and is named "About" and the name, for example "About Detective".
- **The intro is a bottom sheet.** The icon opens the same content the intro page had (the icon in a tonal circle, the name, the about text, "You will write down" with the numbered parts, or "You will keep" with what a supplement holds) in a modal bottom sheet over the same screen. It has a full-width **I understand** button that closes it; swiping it down, tapping outside it or going back closes it too. Nothing typed on the screen underneath is touched.
- **Not shown on** the Exercises list, the Supplements list, the Things I like about me edit screen, or the Coping kit dialogs.
- **A longer title next to the icons.** With the (i) and the pencil, the Things I like about me title has about 216 wide instead of about 256, so it wraps to two lines at the normal text size. The wrapping app bar built for large text already allows this.

## Capabilities

### New Capabilities

- `intro-sheet`: the info icon, where it appears, the bottom sheet it opens and its content, the I understand button and how the sheet closes, and its accessibility.

### Modified Capabilities

- `exercise-list`: a card opens the thought picker; the intro page requirement is removed, since its content and Start button no longer exist as a page.
- `supplement-list`: a card opens the supplement's own screen; the intro page requirement is removed, and the Things I like about me card opens its screen.
- `exercise-doneness`: the part labels are listed in the intro sheet instead of the intro page (ED-005).

## Tickets

| Ticket | Name | Depends on | Summary |
|---|---|---|---|
| T001 | intro-sheet | — | The shared bottom sheet, the info icon button, and their tests, replacing the shared intro page widget |
| T002 | exercises-intro-sheet | T001 | Exercises cards open the picker, the intro screen and its routes are removed, the icon goes on the picker and the four forms |
| T003 | supplements-intro-sheet | T001 | Supplements cards open the screen, the intro screen and its routes are removed, the icon goes on the Coping kit and Things I like about me screens |

## Impact

- **Users and features** (GLOSSARY.md): Me; Exercises and Supplements.
- **Out of scope**: any change to what the intros say, the picker's behavior, the forms, the supplements' content, a first-time automatic intro, remembering that an intro was read, and the Exercises and Supplements lists.
- **Code**: `lib/shared/` (the sheet and the info icon button replace `intro_page.dart`), `lib/app/router.dart` (the intro routes), the exercise and supplement catalogs (`introRoute` becomes a plain base path), `lib/features/exercises/` and `lib/features/supplements/` (the cards' taps, the two intro screens removed, the icon on seven screens), and the tests that tap through the intros.
- **Data**: none.
- **GLOSSARY.md**: probably no change. It has no term for the intro, and its Features rows do not mention it; a check at archive will confirm.
- **ARCHITECTURE.md**: no change.
- **Purposes** of `exercise-list` and `supplement-list` say the user learns what a thing is "before starting it" or "before opening it". That is still roughly true through the (i) but should be reworded when the specs are synced.
- **UI**: yes, so `mockup.html` is expected. It covers the Exercises list leading to the picker, the picker and a form with the icon and with the sheet open, the Brace yourself form, the new-thought mode, the Supplements list leading to the Coping kit and its sheet, the Things I like about me screen with its two-line title and its sheet, its empty state, and a long sheet scrolled.

---
status: done
depends_on: [T001]
---

# Design

## Context

`ThoughtForm` is one widget doing two jobs: it is a `Scaffold` with an app bar (Cancel in capture, the trash icon in edit) and, inside a scroll view, the fields, the rating slider (capture only) and the Save button, with the controllers, validation errors, chosen rating and `_saving` flag as its state. `NewThoughtScreen` saves through `ThoughtsDao.createThought` and goes to Thoughts; the edit screen goes back to the list. The intro page shows a message and a capture button when there are no thoughts. After T001 the picker is one shared screen. Behavior is in `exercise-thought-picker`, `exercise-list` and `thought-capture`.

## Goals / Non-Goals

**Goals:**
- The capture form's fields, rating and Save usable inside another screen, with capture and edit behaving exactly as before.
- "Create new thought" in the picker, and the empty-state form.
- The intro page's Start always working.

**Non-Goals:**
- No change to what capture or edit do on save, or to their app bars.
- No new validation rules, and no change to the thought data layer.

## Decisions

- **Extract a body, keep the shell.** A new `ThoughtFormBody` in `lib/features/thoughts/widgets/thought_form_body.dart` holds the controllers, errors, chosen rating and save logic, and builds only a `Column` (situation, anxious thought, the rating slider in create mode, and the full-width Save button). It has the same two modes as today (`create` with `onCreate`, `edit` with `initial` and `onEdit`). `ThoughtForm` becomes the `Scaffold` and app bar around it, inside its existing `SingleChildScrollView`. Alternative: pass a "no Scaffold" flag to `ThoughtForm`; rejected because a widget that is sometimes a screen and sometimes a fragment is harder to read and test.
- **Saving state for the trash icon.** The edit screen's trash icon is disabled while a save runs. With the state inside the body, the body reports it through an optional `onSavingChanged` callback and `ThoughtForm` keeps a bool for the app bar. Behavior stays the same.
- **Where it lives.** It stays in `features/thoughts/widgets/`. It is the thoughts feature's UI, and it depends on that feature's validators and rating picker; moving it to `shared/` would drag those along. The exercises feature already imports the thoughts providers, so importing a thoughts widget follows existing practice.
- **Picker flow.** `ExercisePickScreen` becomes stateful about whether the form is open (`_creating`). The form shows when `_creating` is true or when the thought list is empty. The button is a `TextButton.icon` ("Create new thought", add icon) that flips to "Cancel" while the form is open; the dropdown stays visible above it. In the empty case the dropdown and its prompt are not built and the Cancel button is not shown (ET-014).
- **Creating.** The body's `onCreate` calls `createThought`, which returns the new id, then pushes `exercise.formRoute(id)` and waits for the push to finish; when the user comes back, it sets `_creating` to false. The body is created with a fresh key each time it is revealed, so a second reveal starts empty (and Cancel discards typing). The dropdown picks the new thought up by itself, because the thoughts list is a stream, and it is not done yet (ET-013). With no thoughts before, `_creating` false and a non-empty list hide the form after returning (ET-015).
- **Scrolling.** The dropdown, the button and the form sit in one `SingleChildScrollView` so the keyboard and the rating slider never overflow. The dropdown menu overlays the page as before.
- **Intro page.** `ExerciseIntroScreen` no longer watches `thoughtsProvider`: no loading wait, no message, no capture button, and Start always shown. It can become a plain `StatelessWidget`. `needAThoughtMessage` is deleted.
- **Capture screens unchanged.** `NewThoughtScreen` and the edit screen keep their callbacks; only `ThoughtForm`'s internals move.
- **No deviation** from `ARCHITECTURE.md`.

## Risks / Trade-offs

- [The extraction could change capture or edit behavior] → `thought_form_test.dart`, `capture_thought_test.dart` and `edit_thought_test.dart` must pass unchanged before anything is built on it; that is the first task.
- [A form inside the picker next to an open dropdown menu can overlap] → the menu is a popup over the page; a widget test opens the form and the menu and checks both remain usable.
- [Saving, pushing and then hiding the form while the body is disposed could touch a dead state] → every callback checks `mounted`, as the existing form does.
- [The first saved thought with no dropdown shown before] → covered by a test that creates the first thought, goes back, and finds the dropdown with it listed.
- [The router's picker route is built from the catalog but the Detective form still pops to the literal path] → the path is unchanged, so both agree; a test covers leaving the form after a delete.

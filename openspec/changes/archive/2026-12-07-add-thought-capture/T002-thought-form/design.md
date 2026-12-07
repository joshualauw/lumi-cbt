---
status: done
depends_on: [T001]
---

# Design

## Context

T001 provides the tables, data access and `useDb()`. There is no form code yet and `zod` is not installed (ARCHITECTURE.md lists it for form input). Behavior is in `thought-capture`: TC-001 to TC-011 and TC-015.

## Goals / Non-Goals

**Goals:**
- One form used for both capture and edit.
- Required-field rules and a 0-10 rating slider, starting at 5, that meets the accessibility baseline.
- Screens for `/thoughts/new` and `/thoughts/[id]/edit`.

**Non-Goals:**
- No list, detail or delete (T003).
- No unsaved-changes prompt; leaving the form simply discards it.

## Decisions

- **Validation** with a Zod schema in `src/features/thoughts/data/thought-input.ts`: situation and anxious thought are trimmed and must be non-empty (TC-002, TC-003, TC-005); the rating is an integer from 0 to 10 and is required on capture only (the slider always supplies one). The form runs it on save and shows each field's error under that field. No form library; plain React state is enough for three fields.
- **One form component** (`components/thought-form.tsx`) with a `mode` of `create` or `edit`. In `edit` mode it hides the rating (TC-010) and the save call only updates the two text fields.
- **Rating input** (`components/rating-picker.tsx`): a slider from `@react-native-community/slider`, minimum 0, maximum 10, step 1, starting at 5 (TC-006, TC-015). A large readout shows the current number, with "0 = not at all" and "10 = completely" at the ends; the control is at least 48dp tall and uses the native slider's accessibility (adjustable by swipe). Because it always holds a value, saving without touching it stores 5 and there is no "no rating" error. Alternative: eleven buttons, which was the first design; replaced because the user prefers a slider, and the package ships with Expo Go so it needs no custom build.
- **Deviation from ARCHITECTURE.md (UI row):** it says "no component library for v1". React Native core has no slider, so this ticket adds one small native package for it. Archive should note the exception.
- **Routes** are thin files in `src/app/thoughts/` (`new.tsx`, `[id]/edit.tsx`) that render screens from `src/features/thoughts/screens/`. They are pushed over the tabs by the root Stack, so the tab bar is hidden there; AN-004 covers the two areas, not these screens.
- **Own header:** the root Stack has `headerShown: false`, so each screen draws a title and a Cancel button. Cancel and the system back action both discard the input (TC-007, TC-011).
- **After saving:** capture replaces the route with the Thoughts list; edit goes back to the detail. Both call `notifyChanged()`.

## Risks / Trade-offs

- [Two routes share one form, so the `mode` switch can grow] → keep it to the rating and the save call only.
- [No unsaved-changes prompt can lose a long entry] → accepted for v1; revisit if it hurts.
- [Dragging to an exact whole number can be fiddly] → step 1 and a large readout; the value can be nudged until it matches.
- [A pre-set 5 can nudge how people rate] → accepted by the user; the readout makes the starting value visible.

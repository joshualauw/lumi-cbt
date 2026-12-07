# Tasks

## 1. Validation

- [x] 1.1 [feat] Install `zod`; verify `npm ls zod` lists it
- [x] 1.2 [feat] Add `src/features/thoughts/data/thought-input.ts` with the Zod schema (trimmed non-empty texts, integer rating 0-10 required on capture only); verify `npx tsc --noEmit` passes
- [x] 1.3 [test] Test the schema: empty text, spaces-only text, a missing rating and an out-of-range rating are rejected, valid input passes (drop the "TC-004" label from the missing-rating test; the schema rule stays as a safety net); verify the tests pass (covers TC-002, TC-003, TC-005)

## 2. Rating slider

- [x] 2.1 [feat] Install `@react-native-community/slider` with `npx expo install`; verify `npm ls @react-native-community/slider` lists the Expo-pinned version and `npx tsc --noEmit` passes
- [x] 2.2 [feat] Replace the buttons in `components/rating-picker.tsx` with a slider: 0 to 10, step 1, starting at 5, a large readout of the current value, "0 = not at all" and "10 = completely" labels, at least 48dp tall; verify it renders in a Testing Library render
- [x] 2.3 [test] Test the picker: it is set to minimum 0, maximum 10, step 1, starts at 5, shows the value it holds and reports the new value when the slider changes; verify the tests pass (covers TC-006, TC-015)

## 3. Form and screens

- [x] 3.1 [feat] Update `components/thought-form.tsx` so the rating state starts at 5 (create mode only; edit mode still hides the rating), keeping per-field errors and the Cancel action; verify it renders both modes
- [x] 3.2 [feat] Add the capture and edit screens and the thin routes `src/app/thoughts/new.tsx` and `src/app/thoughts/[id]/edit.tsx`; verify `renderRouter` opens `/thoughts/new` and `/thoughts/1/edit`
- [x] 3.3 [test] Test the capture flow with the slider: a valid save with the slider moved stores that rating and leaves the form, saving without touching the slider stores 5, each missing or blank text field shows its error and saves nothing, cancelling saves nothing (remove the "no rating chosen" test); verify the tests pass (covers TC-001, TC-002, TC-003, TC-005, TC-007, TC-015)
- [x] 3.4 [test] Test the edit flow: new text is saved with the rating unchanged, a cleared field shows an error and keeps the old text, no rating slider is shown, cancelling keeps the old text; verify the tests pass (covers TC-008, TC-009, TC-010, TC-011)

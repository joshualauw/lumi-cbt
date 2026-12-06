# Tasks

## 1. Tab navigation

- [x] 1.1 [feat] Add the tab layout in `src/app/(tabs)/_layout.tsx` with two tabs, Thoughts and Exercises, an icon and accessibility label each, colors from `src/theme/`; verify `npx tsc --noEmit` and `npm run lint` pass
- [x] 1.2 [feat] Add route files `index.tsx` (Thoughts, first route) and `exercises.tsx`, each rendering a placeholder component from `src/features/`; verify `npx expo export --platform android` bundles without errors
- [x] 1.3 [feat] Build the two placeholder components so each shows only its area name, using theme tokens; verify no other content renders
- [x] 1.4 [test] Render the router with `expo-router/testing-library` (test files outside `src/app/`) and check the bar and tab switching; verify tests pass (covers AN-001, AN-002, AN-003, AN-004)
- [x] 1.5 [test] Check the app opens on Thoughts, including after being left on Exercises and relaunched; verify tests pass (covers AN-005, AN-006)
- [x] 1.6 [test] Check each placeholder shows only its area name; verify tests pass (covers AN-007, AN-008)

## 2. Integration

- [x] 2.1 [test] Run `npm test`, `npm run lint` and `npx tsc --noEmit` together; verify all pass (covers AN-001 to AN-008). Trying the app in Expo Go is the user's own manual test, not a task

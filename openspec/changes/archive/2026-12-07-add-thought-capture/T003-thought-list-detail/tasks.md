# Tasks

## 1. List

- [x] 1.1 [feat] Add `components/thought-row.tsx`: anxious thought on two lines, situation on one, short date, rating badge, 48dp pressable with an accessibility label; verify it renders with sample data
- [x] 1.2 [feat] Replace the placeholder in `screens/thoughts-screen.tsx` with the header and New thought button, the newest-first list, the empty state, and navigation to `/thoughts/new` and the detail route; verify the Thoughts tab renders in `renderRouter`
- [x] 1.3 [test] Test the list: row content, newest first, long text cut to two lines, latest rating shown, empty message, list replacing the message after the first save (capturing through the rating slider instead of buttons), New thought button opening the form with and without thoughts; verify the tests pass (covers TC-001, TL-001, TL-002, TL-003, TL-004, TL-005, TL-006, TL-007, TL-008)

## 2. Detail and delete

- [x] 2.1 [feat] Add `src/app/thoughts/[id].tsx`, `screens/thought-detail-screen.tsx` and a `useThought(id)` hook showing situation, anxious thought, current rating, full date, and Edit and Delete actions; verify `renderRouter` opens `/thoughts/1`
- [x] 2.2 [feat] Add delete with an `Alert` (Cancel and a destructive Delete) that deletes, calls `notifyChanged()` and returns to the list; verify the alert appears when Delete is tapped
- [x] 2.3 [test] Test the detail: tapping a row opens it with all four fields plus Edit and Delete, and leaving returns to the list; verify the tests pass (covers TL-009, TL-010)
- [x] 2.4 [test] Test delete: confirming removes the thought from the list, cancelling keeps it; verify the tests pass (covers TC-012, TC-013)

## 3. Navigation

- [x] 3.1 [test] Update `src/tests/app/app-navigation.test.tsx`: wrap the tab layout in a `DatabaseProvider` backed by the test database, remove the AN-007 test, and rename the Exercises placeholder check to AN-008; verify the navigation tests pass (covers AN-001, AN-002, AN-003, AN-004, AN-005, AN-006, AN-008)
- [x] 3.2 [test] Run the whole suite, lint and type check; verify `npm test`, `npm run lint` and `npx tsc --noEmit` all pass

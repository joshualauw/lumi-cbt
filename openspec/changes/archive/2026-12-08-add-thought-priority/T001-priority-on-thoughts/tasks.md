# Tasks

## 1. Store the priority

- [x] 1.1 [feat] Add the `ThoughtPriority` enum and a nullable `priority` column to the thoughts table, bump `schemaVersion` to 5 and add `from4To5` (add the column, rows stay null); verify codegen and `make-migrations` produce `drift_schema_v5.json`, the steps file and the migration tests with no analyzer errors
- [x] 1.2 [feat] Add `priority` to `ThoughtSummary`, `_summarySql` and `_toSummary`, and a required priority to `createThought` and `updateThoughtText`; verify `flutter analyze` is clean
- [x] 1.3 [test] Cover the DAO: a created thought keeps its priority, an edit changes it in place without touching belief ratings, and a thought with a null priority reads back as none (covers TC-039, TC-044, TC-045)
- [x] 1.4 [test] Migrate a v4 database with thoughts to v5 and verify every thought survives with a null priority (covers TC-043)

## 2. Validate and pick

- [x] 2.1 [feat] Add `ThoughtField.priority`, the "Choose a priority" message, and the priority to `ThoughtText`, `validateThoughtText` and `validateNewThought`; verify an unchosen priority fails both validators
- [x] 2.2 [test] Cover the validators: missing priority fails for create and for edit, a chosen one passes (covers TC-038, TC-043)
- [x] 2.3 [feat] Build `PriorityPicker`: three equal boxes Low, Medium, High side by side, at least 48dp tall, chosen box with a primary border and highlighted text, selected state in its semantics; verify in a widget test
- [x] 2.4 [test] Cover the picker alone: three labels, none chosen at first, one chosen at a time, change of choice (covers TC-033, TC-035, TC-036, TC-037)

## 3. Wire into the forms

- [x] 3.1 [feat] Show "How much attention does this thought deserve?" and the picker in `ThoughtFormBody` in create and edit modes, pre-filled when editing, with the field error shown under it; pass the priority through the create and edit callbacks and `EditThoughtScreen`; verify capture, edit and the exercise picker's new-thought form all show it
- [x] 3.2 [test] Capture and picker form tests: sentence shown, saving without a priority shows the error and saves nothing, saving with High stores High, the exercise picker's new-thought form behaves the same (covers TC-034, TC-038, TC-039, TC-040)
- [x] 3.3 [test] Edit form tests: shows the saved priority, changing it and saving keeps text and rating, a thought without a priority starts unchosen and cannot be saved until one is chosen (covers TC-041, TC-042, TC-043)
- [x] 3.4 [refactor] Update existing tests and helpers that build `ThoughtText`, call `createThought` or fill the capture form so they pass a priority; verify `flutter test` passes

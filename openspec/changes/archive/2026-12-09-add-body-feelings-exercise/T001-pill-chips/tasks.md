# Tasks

## 1. The pill group

- [x] 1.1 [refactor] Remove the scrolling and dense modes (and `denseTapHeight`) from `PillChips<T>` so it is only the wrapped group, and drop their use in the Body feelings code; verify `flutter analyze` is clean and the wrapped group looks and behaves as before
- [x] 1.2 [test] Update the pill tests to the wrapped group only: every option shown in its given order, toggling reports the value, selected look, eight pills wrap onto two or three lines on a phone width, tap area at least 48dp tall, selected state in semantics; remove the scrolling and dense tests (covers BF-003, BF-004)

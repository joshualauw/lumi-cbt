# Tasks

## 1. The cards

- [x] 1.1 [feat] In `things_i_like_screen.dart` replace `_LineRow` with a `_LineCard` (outlined card, `Spacing.lg` padding, a 36-across tonal circle with the number in `labelLarge`, the text in plain `bodyLarge`, top-aligned with a 6 text offset, no line limit) with `Spacing.md` between cards, one card per saved line and nothing for lines not yet written, and the counter and semantics as before; build to the mockup's list frames and verify with six, ten and twelve lines
- [x] 1.2 [test] Card tests: a written line is an outlined card with a `primaryContainer` circle holding its number, line 10 holds "10" on one line, only the written lines are shown (three lines give three cards and nothing for 4 to 10), twelve lines are twelve cards, a long line is shown in full, tapping a card changes nothing, the order written and the "n of 10" counter are kept; verify the tests pass (covers TI-002, TI-003, TI-004, TI-005, TI-006, TI-027, TI-028, TI-029, TI-031)
- [x] 1.3 [test] Empty and spoken tests: nothing written shows the message and Start writing and no card, and a written card is read as "2, Funny"; verify the tests pass (covers TI-007, TI-008, TI-033)

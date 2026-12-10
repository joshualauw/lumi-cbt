# Tasks

## 1. The guards

- [x] 1.1 [test] Add `test/theme/no_hardcoded_colors_test.dart`: every `.dart` file under `lib/` except `lib/theme/` has no `Color(0x`, no `Colors.` followed by anything but `transparent`, and no `Color.fromARGB` or `Color.fromRGBO`, outside comment lines, with a failure message listing `file:line` and saying fixed colors belong in `lib/theme/`; verify it passes now and fails when a stray `Colors.white` is added temporarily
- [x] 1.2 [test] Add `test/theme/mockup_tokens_test.dart`: parse the `--m-*` `light-dark()` pairs in `openspec/schemas/lumi/templates/mockup.html`, compare each to the matching role of `ColorScheme.fromSeed(lumiSeedColor)` in light and dark through a name table, compare the `--m-belief-*` and `--m-priority-*` tokens to the constants in `lib/theme/`, and fail on a missing template, an unknown token or a mismatch with a message saying to update the template skeleton; verify it passes and fails when one token is changed temporarily
- [x] 1.3 [test] Add `test/theme/fixed_colors_contrast_test.dart`: the three belief ring colors and the three priority flag colors each have a WCAG contrast of at least 3.0 against `surface` and `surfaceContainerLow` in both schemes, printing the ratios; verify the tests pass (covers AT-012, AT-013)

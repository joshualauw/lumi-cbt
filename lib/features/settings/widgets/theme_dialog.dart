import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../logic/theme_choice.dart';
import '../providers/theme_providers.dart';

/// The three choices, in the order the dialog lists them.
const List<ThemeMode> _choices = [
  ThemeMode.system,
  ThemeMode.light,
  ThemeMode.dark,
];

/// Opens the Theme dialog: System default, Light and Dark as single-choice
/// rows, the current one marked. Tapping a row saves it, applies it at once and
/// closes the dialog. Going back or tapping outside closes it unchanged.
Future<void> showThemeDialog(BuildContext context, WidgetRef ref) {
  final current = ref.read(themeModeProvider).value ?? ThemeMode.system;

  return showDialog<void>(
    context: context,
    builder: (dialogContext) => SimpleDialog(
      title: const Text('Theme'),
      children: [
        for (final mode in _choices)
          _ThemeRow(
            mode: mode,
            selected: mode == current,
            onTap: () {
              if (mode != current) setThemeMode(ref, mode);
              Navigator.of(dialogContext).pop();
            },
          ),
      ],
    ),
  );
}

/// One choice: a radio mark and its name, at least 48 high, read aloud with
/// whether it is selected.
class _ThemeRow extends StatelessWidget {
  const _ThemeRow({
    required this.mode,
    required this.selected,
    required this.onTap,
  });

  final ThemeMode mode;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      minTileHeight: 48,
      selected: selected,
      onTap: onTap,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
      ),
      title: Text(themeChoiceLabel(mode)),
    );
  }
}

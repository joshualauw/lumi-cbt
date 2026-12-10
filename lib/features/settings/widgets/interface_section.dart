import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/theme_choice.dart';
import '../providers/theme_providers.dart';
import 'settings_tile.dart';
import 'theme_dialog.dart';

/// The Interface section of Settings: a small label, then the Theme tile,
/// whose hint is the current choice. Unlike the Storage tiles it never
/// disables, so it stays usable while an import or a delete runs.
class InterfaceSection extends ConsumerWidget {
  const InterfaceSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final choice = ref.watch(themeModeProvider).value ?? ThemeMode.system;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Interface',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        SettingsTile(
          icon: Icons.brightness_6_outlined,
          title: 'Theme',
          description: themeChoiceLabel(choice),
          onTap: () => showThemeDialog(context, ref),
        ),
      ],
    );
  }
}

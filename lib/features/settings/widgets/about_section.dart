import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../providers/app_info_providers.dart';
import 'about_dialog.dart';
import 'settings_tile.dart';

/// The About section of Settings: a small label and the About Lumi tile showing
/// the current app version. Stays enabled while Storage actions are running.
class AboutSection extends ConsumerWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final version = ref.watch(appVersionProvider).value ?? '';
    final description = version.isEmpty ? 'Version' : 'Version $version';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'About',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        SettingsTile(
          icon: Icons.info_outline,
          title: 'About Lumi',
          description: description,
          onTap: () => showAboutLumiDialog(context, version: version),
        ),
      ],
    );
  }
}

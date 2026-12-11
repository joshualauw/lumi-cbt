import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';

const String _appIconAsset = 'assets/icon/lumi_icon.png';

/// Opens the About Lumi dialog with the app icon, name, version, description,
/// and workbook attribution.
Future<void> showAboutLumiDialog(
  BuildContext context, {
  required String version,
}) {
  return showDialog<void>(
    context: context,
    builder: (_) => AboutLumiDialog(version: version),
  );
}

class AboutLumiDialog extends StatelessWidget {
  const AboutLumiDialog({super.key, required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final versionText = version.isEmpty ? 'Version' : 'Version $version';

    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  _appIconAsset,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  semanticLabel: 'Lumi CBT app icon',
                ),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Lumi CBT', style: theme.textTheme.titleLarge),
                    const SizedBox(height: Spacing.xs),
                    Text(
                      versionText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.lg),
          Text(
            'A personal, offline app for capturing anxious thoughts and '
            'working through CBT exercises.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: Spacing.md),
          Text(
            'Exercises and supplements borrowed from CBT Toolbox for Children '
            '& Adolescents (Phifer, Crowder, Elsenraat, Hull; PESI, 2017).',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

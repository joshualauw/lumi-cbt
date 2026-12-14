import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import 'settings_tile.dart';

/// The Storage section of Settings: a small label, then Export data, Export as
/// PDF, Import data and Delete everything as plain tiles. An action is disabled
/// until its callback is given, and while [busy].
class StorageSection extends StatelessWidget {
  const StorageSection({
    super.key,
    this.onExport,
    this.onExportPdf,
    this.onImport,
    this.onDeleteEverything,
    this.busy = false,
  });

  final VoidCallback? onExport;
  final VoidCallback? onExportPdf;
  final VoidCallback? onImport;
  final VoidCallback? onDeleteEverything;

  /// True while an action runs: every tile is disabled and a progress bar
  /// shows.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Storage',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        if (busy) const LinearProgressIndicator(),
        SettingsTile(
          icon: Icons.output,
          title: 'Export data',
          description:
              'Export a file that contains your data. This file can be '
              'imported back to the app',
          onTap: busy ? null : onExport,
        ),
        SettingsTile(
          icon: Icons.description_outlined,
          title: 'Export as PDF',
          description:
              'Export a readable PDF report of your thoughts, diary and '
              'supplements',
          onTap: busy ? null : onExportPdf,
        ),
        SettingsTile(
          icon: Icons.input,
          title: 'Import data',
          description:
              'Import your data from a file that was exported by this app. '
              'Any existing data will be replaced',
          onTap: busy ? null : onImport,
        ),
        SettingsTile(
          icon: Icons.delete_forever_outlined,
          title: 'Delete everything',
          description:
              'Delete all thoughts, ratings, exercises, supplements, diary '
              'entries, exposures and daily basics',
          onTap: busy ? null : onDeleteEverything,
          destructive: true,
        ),
        const SizedBox(height: Spacing.sm),
        Text(
          'Exported files are not encrypted. Keep them somewhere private.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

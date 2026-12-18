import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../providers/storage_providers.dart';
import '../widgets/about_section.dart';
import '../widgets/confirm_replace.dart';
import '../widgets/interface_section.dart';
import '../widgets/notification_section.dart';
import '../widgets/storage_section.dart';

/// The Settings area: Interface, Notification, Storage, then About.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final busy = ref.watch(storageActionsProvider);
    final actions = ref.read(storageActionsProvider.notifier);

    Future<void> run(Future<String?> Function() action) async {
      final message = await action();
      if (message != null && context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(message)));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(Spacing.lg),
        children: [
          const InterfaceSection(),
          const SizedBox(height: Spacing.xl),
          const NotificationSection(),
          const SizedBox(height: Spacing.xl),
          StorageSection(
            busy: busy,
            onExport: () => run(actions.export),
            onImport: () => run(
              () => actions.import(
                (name, count) async =>
                    context.mounted &&
                    await confirmReplace(
                      context,
                      fileName: name,
                      thoughtCount: count,
                    ),
              ),
            ),
            onDeleteEverything: () => run(
              () => actions.deleteEverything(
                () async =>
                    context.mounted &&
                    await confirmDelete(
                      context,
                      title: 'Delete everything?',
                      message:
                          'All thoughts, ratings, exercises, supplements, diary '
                          'entries, exposures and daily basics will be deleted. '
                          'This cannot be undone.',
                    ),
              ),
            ),
          ),
          const SizedBox(height: Spacing.xl),
          const AboutSection(),
        ],
      ),
    );
  }
}

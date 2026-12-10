import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../logic/coping_method_input.dart';
import '../logic/supplement_keys.dart';
import '../providers/supplement_providers.dart';
import '../widgets/coping_method_dialog.dart';
import '../widgets/coping_method_card.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/supplement_info_button.dart';

/// The Coping kit: the user's coping methods, newest first, each shown in
/// full. An empty kit shows a short invitation. Nothing is shown while the
/// list loads, so the invitation never flashes.
class CopingKitScreen extends ConsumerWidget {
  const CopingKitScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final methods = ref.watch(copingMethodsProvider).value;

    Future<void> add() async {
      final input = await showCopingMethodDialog(
        context,
        heading: 'Add coping method',
      );
      if (input == null) return;
      await ref
          .read(supplementItemsDaoProvider)
          .addItem(
            supplement: SupplementKeys.copingKit,
            title: input.name,
            details: input.details,
          );
    }

    Future<void> edit(SupplementItem item) async {
      final input = await showCopingMethodDialog(
        context,
        heading: 'Edit coping method',
        initial: CopingMethodInput(name: item.title, details: item.details),
      );
      if (input == null) return;
      await ref
          .read(supplementItemsDaoProvider)
          .updateItem(item.id, title: input.name, details: input.details);
    }

    Future<void> delete(SupplementItem item) async {
      final confirmed = await confirmDelete(
        context,
        title: 'Delete coping method?',
        message: '“${item.title}” will be deleted. This cannot be undone.',
      );
      if (!confirmed) return;
      await ref.read(supplementItemsDaoProvider).deleteItem(item.id);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Coping kit'),
        actions: const [SupplementInfoButton(copingKitSupplement)],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add coping method',
        onPressed: add,
        child: const Icon(Icons.add),
      ),
      body: methods == null
          ? const SizedBox.shrink()
          : methods.isEmpty
          ? const _EmptyKit()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.lg,
                Spacing.lg,
                // Clears the floating button.
                Spacing.lg + 56 + Spacing.lg,
              ),
              itemCount: methods.length,
              separatorBuilder: (_, _) => const SizedBox(height: Spacing.lg),
              itemBuilder: (context, index) => CopingMethodCard(
                item: methods[index],
                onEdit: () => edit(methods[index]),
                onDelete: () => delete(methods[index]),
              ),
            ),
    );
  }
}

class _EmptyKit extends StatelessWidget {
  const _EmptyKit();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Text(
          'Your coping kit is empty. Add things that help when you feel '
          'anxious.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

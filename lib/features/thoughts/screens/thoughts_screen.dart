import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../logic/thought_delete.dart';
import '../providers/thought_providers.dart';
import '../widgets/thought_row.dart';

/// The Thoughts area: every saved thought, newest first, with a button to
/// capture a new one. Each card's menu edits, rescores or deletes it.
class ThoughtsScreen extends ConsumerWidget {
  const ThoughtsScreen({super.key});

  /// Asks first (the same confirmation as the edit page), then deletes.
  Future<void> _delete(BuildContext context, WidgetRef ref, int id) async {
    final confirmed = await confirmDelete(
      context,
      title: deleteThoughtTitle,
      message: deleteThoughtMessage,
    );
    if (!confirmed) return;
    await ref.read(thoughtsDaoProvider).deleteThought(id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thoughts = ref.watch(thoughtsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Thoughts')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/thoughts/new'),
        // Icon only; the tooltip is also its accessible name.
        tooltip: 'New thought',
        child: const Icon(Icons.add),
      ),
      body: thoughts.when(
        data: (list) => list.isEmpty
            ? const _EmptyMessage()
            : ListView.separated(
                // Room under the last row for the floating button.
                padding: const EdgeInsets.fromLTRB(
                  Spacing.lg,
                  Spacing.lg,
                  Spacing.lg,
                  96,
                ),
                itemCount: list.length,
                separatorBuilder: (_, _) => const SizedBox(height: Spacing.sm),
                itemBuilder: (context, index) {
                  final thought = list[index];
                  return ThoughtRow(
                    thought: thought,
                    onEdit: () => context.push('/thoughts/${thought.id}/edit'),
                    // Rescore comes later; for now the menu just closes.
                    onRescore: () {},
                    onDelete: () => _delete(context, ref, thought.id),
                  );
                },
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Could not load your thoughts.')),
      ),
    );
  }
}

class _EmptyMessage extends StatelessWidget {
  const _EmptyMessage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Text(
          'No thoughts yet. When one comes up, tap the + button and write it '
          'down.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

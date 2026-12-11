import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_list_query.dart';
import '../providers/thought_providers.dart';
import '../widgets/delete_thought.dart';
import '../widgets/rescore_dialog.dart';
import '../widgets/thought_row.dart';
import '../widgets/thought_search_bar.dart';

/// The Thoughts area: pill search/sort bar above every saved thought (default
/// Priority Highest) with a button to capture a new one.
class ThoughtsScreen extends ConsumerWidget {
  const ThoughtsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thoughts = ref.watch(thoughtsProvider);
    final queryState = ref.watch(thoughtListQueryProvider);

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/thoughts/new'),
        tooltip: 'New thought',
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const ThoughtSearchBar(),
            Expanded(
              child: thoughts.when(
                data: (all) {
                  if (all.isEmpty) return const _EmptyMessage();
                  final visible = applyThoughtListQuery(
                    all,
                    query: queryState.query,
                    sort: queryState.sort,
                  );
                  if (visible.isEmpty) return const _NoMatchesMessage();
                  return ListView.separated(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    // Room under the last row for the floating button.
                    padding: const EdgeInsets.fromLTRB(
                      Spacing.lg,
                      Spacing.sm,
                      Spacing.lg,
                      96,
                    ),
                    itemCount: visible.length,
                    separatorBuilder: (_, _) =>
                        const SizedBox(height: Spacing.md),
                    itemBuilder: (context, index) {
                      final thought = visible[index];
                      return ThoughtRow(
                        thought: thought,
                        onOpen: () => context.push('/thoughts/${thought.id}'),
                        onEdit: () =>
                            context.push('/thoughts/${thought.id}/edit'),
                        onRescore: () =>
                            showRescoreDialog(context, thought: thought),
                        onDelete: () =>
                            confirmAndDeleteThought(context, ref, thought.id),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) =>
                    const Center(child: Text('Could not load your thoughts.')),
              ),
            ),
          ],
        ),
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

class _NoMatchesMessage extends StatelessWidget {
  const _NoMatchesMessage();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Text(
          'No thoughts match your search.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

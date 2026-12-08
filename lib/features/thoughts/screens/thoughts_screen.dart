import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../providers/thought_providers.dart';
import '../widgets/delete_thought.dart';
import '../widgets/rescore_dialog.dart';
import '../widgets/thought_row.dart';

/// The Thoughts area: every saved thought, newest first, with a button to
/// capture a new one. Each card's menu edits, rescores or deletes it. Cards
/// start collapsed each time the screen is opened.
class ThoughtsScreen extends ConsumerStatefulWidget {
  const ThoughtsScreen({super.key});

  @override
  ConsumerState<ThoughtsScreen> createState() => _ThoughtsScreenState();
}

class _ThoughtsScreenState extends ConsumerState<ThoughtsScreen> {
  final _expanded = <int>{};
  GoRouter? _router;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final router = GoRouter.of(context);
    if (router != _router) {
      _router?.routerDelegate.removeListener(_collapseWhenLeft);
      _router = router..routerDelegate.addListener(_collapseWhenLeft);
    }
  }

  @override
  void dispose() {
    _router?.routerDelegate.removeListener(_collapseWhenLeft);
    super.dispose();
  }

  // The tab shell keeps this screen alive behind other pages, so leaving the
  // list is seen through the router rather than through dispose.
  void _collapseWhenLeft() {
    final path = _router?.routerDelegate.currentConfiguration.uri.path;
    if (mounted && path != '/thoughts' && _expanded.isNotEmpty) {
      setState(_expanded.clear);
    }
  }

  void _toggle(int id) => setState(() {
    if (!_expanded.remove(id)) _expanded.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final thoughts = ref.watch(thoughtsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Thoughts')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/thoughts/new'),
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
                    expanded: _expanded.contains(thought.id),
                    onToggleRatings: () => _toggle(thought.id),
                    onOpen: () => context.push('/thoughts/${thought.id}'),
                    onEdit: () => context.push('/thoughts/${thought.id}/edit'),
                    onRescore: () =>
                        showRescoreDialog(context, thought: thought),
                    onDelete: () =>
                        confirmAndDeleteThought(context, ref, thought.id),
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

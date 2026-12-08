import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../providers/thought_providers.dart';
import '../widgets/delete_thought.dart';
import '../widgets/rating_history_card.dart';
import '../widgets/rescore_dialog.dart';
import '../widgets/thought_quote_card.dart';

/// One thought with its belief rating history, and actions to edit, delete
/// or rescore it. Leaves for the list when the thought is gone.
class ThoughtDetailScreen extends ConsumerWidget {
  const ThoughtDetailScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(thoughtProvider(thoughtId), (_, next) {
      if (next.hasValue && next.value == null) {
        popOrGo(context, '/thoughts');
      }
    });

    return ref
        .watch(thoughtProvider(thoughtId))
        .when(
          data: (thought) => thought == null
              ? const Scaffold()
              : _DetailView(thought: thought),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Scaffold(
            body: Center(child: Text('Could not open this thought.')),
          ),
        );
  }
}

class _DetailView extends ConsumerWidget {
  const _DetailView({required this.thought});

  final ThoughtSummary thought;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ratings = ref.watch(ratingHistoryProvider(thought.id));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Thought'),
        actions: [
          EditIconButton(
            tooltip: 'Edit thought',
            onPressed: () => context.push('/thoughts/${thought.id}/edit'),
          ),
          DeleteIconButton(
            tooltip: 'Delete thought',
            onPressed: () => confirmAndDeleteThought(context, ref, thought.id),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: [
            ThoughtQuoteCard(thought: thought),
            const SizedBox(height: Spacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Belief ratings',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                FilledButton.tonal(
                  onPressed: () => showRescoreDialog(context, thought: thought),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(48, 48),
                  ),
                  child: const Text('Rescore'),
                ),
              ],
            ),
            const SizedBox(height: Spacing.md),
            ...ratings.when(
              data: (list) => [
                for (final rating in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Spacing.sm),
                    child: RatingHistoryCard(
                      value: rating.value,
                      givenAt: rating.createdAt,
                    ),
                  ),
              ],
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (_, _) => const [Text('Could not load the ratings.')],
            ),
          ],
        ),
      ),
    );
  }
}

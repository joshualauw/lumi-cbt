import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../logic/thought_date.dart';
import '../providers/thought_providers.dart';

/// The Edit and Delete buttons are at least this fraction of the content width.
const double _buttonMinWidthFraction = 0.75;

/// One thought in full, with Edit and Delete. Leaves by itself when the
/// thought is gone: right after a confirmed delete, or for an unknown id.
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

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this thought?'),
        content: const Text(
          'Its ratings are deleted too. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(thoughtsDaoProvider).deleteThought(thought.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Thought')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Detail(label: 'Situation', value: thought.situation),
              const SizedBox(height: Spacing.lg),
              _Detail(label: 'Anxious thought', value: thought.anxiousThought),
              const SizedBox(height: Spacing.lg),
              _Detail(
                label: 'Belief rating',
                value: '${thought.currentRating} / 10',
              ),
              const SizedBox(height: Spacing.lg),
              _Detail(
                label: 'Captured',
                value: formatThoughtDate(thought.createdAt),
              ),
              // A large gap between the details and the buttons.
              const SizedBox(height: Spacing.xxl),
              // Centered and not full width: both buttons are the same width,
              // at least half the content width (more if a label needs it),
              // and 48 high.
              LayoutBuilder(
                builder: (context, constraints) => Center(
                  child: IntrinsicWidth(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth:
                            constraints.maxWidth * _buttonMinWidthFraction,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          FilledButton(
                            onPressed: () =>
                                context.push('/thoughts/${thought.id}/edit'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            child: const Text('Edit'),
                          ),
                          const SizedBox(height: Spacing.lg),
                          OutlinedButton(
                            onPressed: () => _confirmDelete(context, ref),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                              foregroundColor: colors.error,
                              side: BorderSide(color: colors.error),
                            ),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.xs),
        Text(value, style: theme.textTheme.bodyLarge),
      ],
    );
  }
}

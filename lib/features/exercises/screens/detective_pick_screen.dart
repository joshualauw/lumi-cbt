import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../providers/exercise_providers.dart';
import '../../thoughts/providers/thought_providers.dart';

/// Shown on a thought's option once it already has a Detective.
const String detectiveDoneMark = 'Detective done';

/// Choose which thought to run Detective on, from a dropdown of every saved
/// thought, latest first. Choosing one opens its Detective form.
class DetectivePickScreen extends ConsumerStatefulWidget {
  const DetectivePickScreen({super.key});

  @override
  ConsumerState<DetectivePickScreen> createState() =>
      _DetectivePickScreenState();
}

class _DetectivePickScreenState extends ConsumerState<DetectivePickScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open(int thoughtId) async {
    await context.push('/exercises/detective/thought/$thoughtId');
    // Back from the form: ready to choose again.
    if (mounted) _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final thoughts = ref.watch(thoughtsProvider);
    final done = ref.watch(detectiveDoneIdsProvider).value ?? const <int>{};

    return Scaffold(
      appBar: AppBar(title: const Text('Detective')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: thoughts.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const Center(child: Text('Could not load your thoughts.')),
            data: (list) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Which thought do you want to investigate?',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: Spacing.lg),
                DropdownMenu<int>(
                  controller: _controller,
                  expandedInsets: EdgeInsets.zero,
                  label: const Text('Thought'),
                  hintText: 'Choose a thought',
                  enableFilter: false,
                  enableSearch: false,
                  requestFocusOnTap: false,
                  menuHeight: 400,
                  onSelected: (id) {
                    if (id != null) _open(id);
                  },
                  dropdownMenuEntries: [
                    for (final thought in list)
                      _entry(context, thought, done.contains(thought.id)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  DropdownMenuEntry<int> _entry(
    BuildContext context,
    ThoughtSummary thought,
    bool isDone,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DropdownMenuEntry<int>(
      value: thought.id,
      // The field shows this once chosen.
      label: thought.anxiousThought,
      style: const ButtonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: Spacing.sm),
        ),
      ),
      labelWidget: Semantics(
        label:
            '${thought.situation}. ${thought.anxiousThought}.'
            '${isDone ? ' $detectiveDoneMark.' : ''}',
        excludeSemantics: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              thought.situation,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            Text(
              thought.anxiousThought,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium,
            ),
            if (isDone)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      size: 16,
                      color: colors.primary,
                    ),
                    const SizedBox(width: Spacing.xs),
                    Text(
                      detectiveDoneMark,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

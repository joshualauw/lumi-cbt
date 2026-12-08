import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/logic/thought_input.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../../thoughts/widgets/thought_form_body.dart';
import '../logic/picker_order.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';

/// Shown on a thought's option once it already has the exercise. The screen
/// already says which exercise it is, so the mark is just the word.
const String doneMark = 'Done';

/// Choose which thought to run an exercise on, from a dropdown of every saved
/// thought: thoughts not yet done first, then done ones, each newest first.
/// Choosing one opens the exercise's form for it. The same screen serves every
/// exercise; the catalog entry supplies the name, the key and the form route.
class ExercisePickScreen extends ConsumerStatefulWidget {
  const ExercisePickScreen({super.key, required this.exercise});

  final ExerciseInfo exercise;

  @override
  ConsumerState<ExercisePickScreen> createState() => _ExercisePickScreenState();
}

class _ExercisePickScreenState extends ConsumerState<ExercisePickScreen> {
  final TextEditingController _controller = TextEditingController();

  // Whether the user opened the new-thought form. With no thoughts saved the
  // form is shown anyway, because there is nothing to choose.
  bool _creating = false;

  // Changes every time the form is hidden, so the next one starts empty.
  int _formGeneration = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _open(int thoughtId) async {
    await context.push(widget.exercise.formRoute(thoughtId));
    // Back from the form: ready to choose again.
    if (mounted) _controller.clear();
  }

  void _hideForm() => setState(() {
    _creating = false;
    _formGeneration++;
  });

  /// Saves the thought exactly as capture does, opens the exercise's form for
  /// it, and hides the form again once the user comes back.
  Future<void> _create(NewThoughtInput input) async {
    final id = await ref
        .read(thoughtsDaoProvider)
        .createThought(
          situation: input.situation,
          anxiousThought: input.anxiousThought,
          rating: input.rating,
        );
    if (!mounted) return;
    await context.push(widget.exercise.formRoute(id));
    if (mounted) _hideForm();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final thoughts = ref.watch(thoughtsProvider);
    final done =
        ref.watch(exerciseDoneIdsProvider(widget.exercise.key)).value ??
        const <int>{};

    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise.name)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: thoughts.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) =>
                const Center(child: Text('Could not load your thoughts.')),
            data: (list) {
              final hasThoughts = list.isNotEmpty;
              final showForm = _creating || !hasThoughts;

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      hasThoughts
                          ? 'Which thought do you want to work on?'
                          : 'Write down the thought you want to work on.',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: Spacing.lg),
                    if (hasThoughts) ...[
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
                          for (final thought in orderForPicker(list, done))
                            _entry(context, thought, done.contains(thought.id)),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _creating
                              ? _hideForm
                              : () => setState(() => _creating = true),
                          icon: Icon(_creating ? Icons.close : Icons.add),
                          label: Text(
                            _creating ? 'Cancel' : 'Create new thought',
                          ),
                        ),
                      ),
                    ],
                    if (showForm) ...[
                      const SizedBox(height: Spacing.lg),
                      ThoughtFormBody.create(
                        key: ValueKey(_formGeneration),
                        onCreate: _create,
                      ),
                    ],
                  ],
                ),
              );
            },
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
            '${isDone ? ' $doneMark.' : ''}',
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
                      doneMark,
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

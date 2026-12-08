import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../../thoughts/widgets/rescore_dialog.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/detective_answers.dart';
import '../logic/exercise_keys.dart';
import '../providers/exercise_providers.dart';
import '../widgets/clue_list_field.dart';

/// Detective on one thought: clues that make it feel true, clues that disprove
/// it, and a realistic thought. Starts from the saved Detective when there is
/// one. Leaves by itself when the thought is gone.
class DetectiveFormScreen extends ConsumerWidget {
  const DetectiveFormScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(thoughtProvider(thoughtId), (_, next) {
      if (next.hasValue && next.value == null) {
        popOrGo(context, '/exercises');
      }
    });

    final thought = ref.watch(thoughtProvider(thoughtId));
    final record = ref.watch(detectiveRecordProvider(thoughtId));

    if (thought.hasError || record.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open this Detective.')),
      );
    }
    if (!thought.hasValue || !record.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final summary = thought.value;
    if (summary == null) return const Scaffold();

    // Built once from what is saved. Later updates (for example right after
    // saving) do not reset what the user is typing.
    return _DetectiveForm(
      key: ValueKey(thoughtId),
      thought: summary,
      initial: record.value ?? DetectiveAnswers.empty,
      hasSavedRecord: record.value != null,
    );
  }
}

class _DetectiveForm extends ConsumerStatefulWidget {
  const _DetectiveForm({
    super.key,
    required this.thought,
    required this.initial,
    required this.hasSavedRecord,
  });

  final ThoughtSummary thought;
  final DetectiveAnswers initial;
  final bool hasSavedRecord;

  @override
  ConsumerState<_DetectiveForm> createState() => _DetectiveFormState();
}

class _DetectiveFormState extends ConsumerState<_DetectiveForm> {
  late final TextEditingController _statement;
  late List<String> _trueClues;
  late List<String> _disproveClues;
  String? _statementError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _statement = TextEditingController(text: widget.initial.statement);
    _trueClues = widget.initial.trueClues;
    _disproveClues = widget.initial.disproveClues;
  }

  @override
  void dispose() {
    _statement.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final result = validateDetective(
      trueClues: _trueClues,
      disproveClues: _disproveClues,
      statement: _statement.text,
    );
    final data = result.data;
    if (data == null) {
      setState(() => _statementError = result.statementError);
      return;
    }

    setState(() {
      _statementError = null;
      _saving = true;
    });
    await ref
        .read(exerciseRecordsDaoProvider)
        .saveRecord(
          thoughtId: widget.thought.id,
          exercise: ExerciseKeys.detective,
          answers: data.toJson(),
        );
    if (!mounted) return;
    setState(() => _saving = false);

    // Only "Rescore now" returns true; Not now and every dismissal end on
    // Thoughts. The sheet is closed before the dialog opens.
    final rescore = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: true,
      enableDrag: true,
      showDragHandle: true,
      builder: (sheetContext) => const _SavedSheet(),
    );
    if (!mounted) return;
    final router = GoRouter.of(context);
    final saved =
        rescore == true &&
        await showRescoreDialog(context, thought: widget.thought);
    router.go('/thoughts');
    if (!saved) return;
    // Push once the list is in place, so Back from the detail lands on it.
    await WidgetsBinding.instance.endOfFrame;
    router.push('/thoughts/${widget.thought.id}');
  }

  /// Asks first, then deletes only this thought's Detective and leaves the
  /// form. Cancelling changes nothing, including what the user has typed.
  Future<void> _delete() async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this Detective?',
      message:
          'Its clues and realistic thought are deleted. The thought stays. '
          'This cannot be undone.',
    );
    if (!confirmed || !mounted) return;

    await ref
        .read(exerciseRecordsDaoProvider)
        .deleteRecord(widget.thought.id, ExerciseKeys.detective);
    if (mounted) popOrGo(context, '/exercises/detective/pick');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detective'),
        actions: [
          if (widget.hasSavedRecord)
            DeleteIconButton(
              tooltip: 'Delete Detective',
              onPressed: _saving ? null : _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ThoughtQuoteCard(thought: widget.thought),
              const SizedBox(height: Spacing.xl),
              ClueListField(
                title: 'Clues that make it feel true',
                initial: widget.initial.trueClues,
                onChanged: (clues) => _trueClues = clues,
              ),
              const SizedBox(height: Spacing.xl),
              ClueListField(
                title: 'Clues that disprove it',
                initial: widget.initial.disproveClues,
                onChanged: (clues) => _disproveClues = clues,
              ),
              const SizedBox(height: Spacing.xl),
              Text('A realistic thought', style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              TextField(
                controller: _statement,
                minLines: 3,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                onChanged: (_) {
                  if (_statementError != null) {
                    setState(() => _statementError = null);
                  }
                },
                decoration: InputDecoration(
                  labelText: 'Realistic thought',
                  hintText:
                      'Given the clues, what is a more realistic way to '
                      'see it?',
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                  errorText: _statementError,
                ),
              ),
              const SizedBox(height: Spacing.xl),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown after saving, until dismissed. Pops true for "Rescore now".
class _SavedSheet extends StatelessWidget {
  const _SavedSheet();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          0,
          Spacing.lg,
          Spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Saved', style: theme.textTheme.titleLarge),
            const SizedBox(height: Spacing.sm),
            Text(
              'Now that you have looked at the clues, how strongly do you '
              'believe this thought?',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Rescore now'),
            ),
            const SizedBox(height: Spacing.sm),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Not now'),
            ),
          ],
        ),
      ),
    );
  }
}

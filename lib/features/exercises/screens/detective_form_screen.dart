import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/detective_answers.dart';
import '../logic/exercise_keys.dart';
import '../providers/exercise_providers.dart';
import '../widgets/clue_list_field.dart';
import '../widgets/exercise_form_loader.dart';
import '../widgets/saved_sheet.dart';

const _savedMessage =
    'Now that you have looked at the clues, how strongly do you believe this '
    'thought?';

/// Detective on one thought: clues that make it feel true, clues that disprove
/// it, and a realistic thought. Starts from the saved Detective when there is
/// one. Leaves by itself when the thought is gone.
class DetectiveFormScreen extends StatelessWidget {
  const DetectiveFormScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseFormLoader<DetectiveAnswers>(
      thoughtId: thoughtId,
      exerciseName: 'Detective',
      recordProvider: detectiveRecordProvider.call,
      builder: (thought, record) => _DetectiveForm(
        thought: thought,
        initial: record ?? DetectiveAnswers.empty,
        hasSavedRecord: record != null,
      ),
    );
  }
}

class _DetectiveForm extends ConsumerStatefulWidget {
  const _DetectiveForm({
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

    await showExerciseSavedSheet(
      context,
      thought: widget.thought,
      message: _savedMessage,
    );
  }

  Future<void> _delete() {
    return confirmAndDeleteExerciseRecord(
      context,
      ref,
      thoughtId: widget.thought.id,
      exerciseKey: ExerciseKeys.detective,
      pickRoute: '/exercises/detective/pick',
      title: 'Delete this Detective?',
      message:
          'Its clues and realistic thought are deleted. The thought stays. '
          'This cannot be undone.',
    );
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

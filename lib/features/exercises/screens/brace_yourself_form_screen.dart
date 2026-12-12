import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/brace_yourself_answers.dart';
import '../logic/exercise_keys.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_form_loader.dart';
import '../widgets/exercise_info_button.dart';
import '../widgets/solution_list_field.dart';

/// Brace yourself on one thought: what the user will do if forced into the
/// situation again, and possible solutions with their pros and cons. Starts
/// from the saved Brace yourself when there is one.
class BraceYourselfFormScreen extends StatelessWidget {
  const BraceYourselfFormScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseFormLoader<BraceYourselfAnswers>(
      thoughtId: thoughtId,
      exerciseName: 'Brace yourself',
      recordProvider: braceYourselfRecordProvider.call,
      builder: (thought, record) => _BraceYourselfForm(
        thought: thought,
        initial: record ?? BraceYourselfAnswers.empty,
        hasSavedRecord: record != null,
      ),
    );
  }
}

class _BraceYourselfForm extends ConsumerStatefulWidget {
  const _BraceYourselfForm({
    required this.thought,
    required this.initial,
    required this.hasSavedRecord,
  });

  final ThoughtSummary thought;
  final BraceYourselfAnswers initial;
  final bool hasSavedRecord;

  @override
  ConsumerState<_BraceYourselfForm> createState() => _BraceYourselfFormState();
}

class _BraceYourselfFormState extends ConsumerState<_BraceYourselfForm> {
  late final TextEditingController _action;
  late List<BraceSolution> _solutions;
  late final bool _hadRecord;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _hadRecord = widget.hasSavedRecord;
    final initial = widget.initial;
    _action = TextEditingController(text: initial.action);
    _solutions = initial.solutions;
  }

  @override
  void dispose() {
    _action.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final data = cleanBraceYourself(
      action: _action.text,
      solutions: _solutions,
    );

    setState(() => _saving = true);
    await ref
        .read(exerciseRecordsDaoProvider)
        .saveRecord(
          thoughtId: widget.thought.id,
          exercise: ExerciseKeys.braceYourself,
          answers: data.toJson(),
        );
    if (!mounted) return;
    setState(() => _saving = false);

    leaveAfterExerciseSave(
      context,
      hadRecord: _hadRecord,
      viewRoute: braceYourselfExercise.viewRoute(widget.thought.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Brace yourself'),
        actions: const [ExerciseInfoButton(braceYourselfExercise)],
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
              Text(
                'What will you do if you are forced into this situation again?',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                'Something small you could do or tell yourself.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              TextField(
                controller: _action,
                minLines: 3,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: 'Action',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: Spacing.xl),
              SolutionListField(
                title: 'Possible solutions',
                initial: widget.initial.solutions,
                onChanged: (solutions) => _solutions = solutions,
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

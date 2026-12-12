import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/exercise_keys.dart';
import '../logic/predict_outcome_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_form_loader.dart';
import '../widgets/exercise_info_button.dart';

/// Predict the outcome on one thought: the worst, best and most likely thing
/// that could happen. Starts from the saved Predict the outcome when there is
/// one.
class PredictOutcomeFormScreen extends StatelessWidget {
  const PredictOutcomeFormScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseFormLoader<PredictOutcomeAnswers>(
      thoughtId: thoughtId,
      exerciseName: 'Predict the outcome',
      recordProvider: predictOutcomeRecordProvider.call,
      builder: (thought, record) => _PredictOutcomeForm(
        thought: thought,
        initial: record ?? PredictOutcomeAnswers.empty,
        hasSavedRecord: record != null,
      ),
    );
  }
}

class _PredictOutcomeForm extends ConsumerStatefulWidget {
  const _PredictOutcomeForm({
    required this.thought,
    required this.initial,
    required this.hasSavedRecord,
  });

  final ThoughtSummary thought;
  final PredictOutcomeAnswers initial;
  final bool hasSavedRecord;

  @override
  ConsumerState<_PredictOutcomeForm> createState() =>
      _PredictOutcomeFormState();
}

class _PredictOutcomeFormState extends ConsumerState<_PredictOutcomeForm> {
  late final TextEditingController _worst;
  late final TextEditingController _best;
  late final TextEditingController _likely;
  late final bool _hadRecord;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _hadRecord = widget.hasSavedRecord;
    final initial = widget.initial;
    _worst = TextEditingController(text: initial.worst);
    _best = TextEditingController(text: initial.best);
    _likely = TextEditingController(text: initial.likely);
  }

  @override
  void dispose() {
    _worst.dispose();
    _best.dispose();
    _likely.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final data = cleanPredictOutcome(
      worst: _worst.text,
      best: _best.text,
      likely: _likely.text,
    );

    setState(() => _saving = true);
    await ref
        .read(exerciseRecordsDaoProvider)
        .saveRecord(
          thoughtId: widget.thought.id,
          exercise: ExerciseKeys.predictOutcome,
          answers: data.toJson(),
        );
    if (!mounted) return;
    setState(() => _saving = false);

    leaveAfterExerciseSave(
      context,
      hadRecord: _hadRecord,
      viewRoute: predictOutcomeExercise.viewRoute(widget.thought.id),
    );
  }

  Widget _question({
    required String question,
    required TextEditingController controller,
    required String label,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        TextField(
          controller: controller,
          minLines: 3,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            labelText: label,
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Predict the outcome'),
        actions: const [ExerciseInfoButton(predictOutcomeExercise)],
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
              _question(
                question: 'What is the worst thing that could happen?',
                controller: _worst,
                label: 'Worst',
              ),
              const SizedBox(height: Spacing.xl),
              _question(
                question: 'What is the best thing that could happen?',
                controller: _best,
                label: 'Best',
              ),
              const SizedBox(height: Spacing.xl),
              _question(
                question: 'What is most likely to happen?',
                controller: _likely,
                label: 'Most likely',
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

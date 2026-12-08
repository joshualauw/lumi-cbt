import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/choice_boxes.dart';
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/exercise_keys.dart';
import '../logic/predict_and_test_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_form_loader.dart';
import '../widgets/saved_sheet.dart';

const _savedMessage =
    'Now that you have planned and predicted, how strongly do you believe '
    'this thought?';

const _rightOptions = [
  ChoiceOption(PredictionRight.asPredicted, 'As predicted'),
  ChoiceOption(PredictionRight.partly, 'Partly'),
  ChoiceOption(PredictionRight.notAsPredicted, 'Not as predicted'),
];

/// Predict and test on one thought: the test the user plans, what they
/// predict, and, once they say they tested it, what happened and whether the
/// prediction was right. Starts from the saved Predict and test when there is
/// one.
class PredictAndTestFormScreen extends StatelessWidget {
  const PredictAndTestFormScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseFormLoader<PredictAndTestAnswers>(
      thoughtId: thoughtId,
      exerciseName: 'Predict and test',
      recordProvider: predictAndTestRecordProvider.call,
      builder: (thought, record) => _PredictAndTestForm(
        thought: thought,
        initial: record ?? PredictAndTestAnswers.empty,
        hasSavedRecord: record != null,
      ),
    );
  }
}

class _PredictAndTestForm extends ConsumerStatefulWidget {
  const _PredictAndTestForm({
    required this.thought,
    required this.initial,
    required this.hasSavedRecord,
  });

  final ThoughtSummary thought;
  final PredictAndTestAnswers initial;
  final bool hasSavedRecord;

  @override
  ConsumerState<_PredictAndTestForm> createState() =>
      _PredictAndTestFormState();
}

class _PredictAndTestFormState extends ConsumerState<_PredictAndTestForm> {
  late final TextEditingController _plan;
  late final TextEditingController _prediction;

  // The result keeps its values while the switch is off, so turning it on
  // again brings them back; it is only saved while the switch is on.
  late final TextEditingController _outcome;
  late bool _tested;
  late PredictionRight? _right;
  String? _planError;
  String? _predictionError;
  String? _outcomeError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _plan = TextEditingController(text: initial.plan);
    _prediction = TextEditingController(text: initial.prediction);
    _outcome = TextEditingController(text: initial.outcome);
    _tested = initial.tested;
    _right = initial.right;
  }

  @override
  void dispose() {
    _plan.dispose();
    _prediction.dispose();
    _outcome.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final result = validatePredictAndTest(
      plan: _plan.text,
      prediction: _prediction.text,
      tested: _tested,
      outcome: _outcome.text,
      right: _right,
    );
    final data = result.data;
    if (data == null) {
      setState(() {
        _planError = result.planError;
        _predictionError = result.predictionError;
        _outcomeError = result.outcomeError;
      });
      return;
    }

    setState(() {
      _planError = _predictionError = _outcomeError = null;
      _saving = true;
    });
    await ref
        .read(exerciseRecordsDaoProvider)
        .saveRecord(
          thoughtId: widget.thought.id,
          exercise: ExerciseKeys.predictAndTest,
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
      exerciseKey: ExerciseKeys.predictAndTest,
      pickRoute: '/exercises/predict-and-test/pick',
      title: 'Delete this Predict and test?',
      message:
          'Your plan, prediction and result are deleted. The thought stays. '
          'This cannot be undone.',
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String? error,
    required VoidCallback onChanged,
  }) {
    return TextField(
      controller: controller,
      minLines: 3,
      maxLines: null,
      textCapitalization: TextCapitalization.sentences,
      keyboardType: TextInputType.multiline,
      onChanged: (_) => onChanged(),
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: true,
        border: const OutlineInputBorder(),
        errorText: error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Predict and test'),
        actions: [
          if (widget.hasSavedRecord)
            DeleteIconButton(
              tooltip: 'Delete Predict and test',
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
              Text(
                'What could you do to test this?',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: Spacing.xs),
              Text(
                'Pick something small and safe, ideally one your therapist '
                'knows about.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.sm),
              _textField(
                controller: _plan,
                label: 'Test plan',
                error: _planError,
                onChanged: () {
                  if (_planError != null) setState(() => _planError = null);
                },
              ),
              const SizedBox(height: Spacing.xl),
              Text(
                'What do you think will happen?',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: Spacing.sm),
              _textField(
                controller: _prediction,
                label: 'Prediction',
                error: _predictionError,
                onChanged: () {
                  if (_predictionError != null) {
                    setState(() => _predictionError = null);
                  }
                },
              ),
              const SizedBox(height: Spacing.lg),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('I tested it', style: theme.textTheme.titleMedium),
                value: _tested,
                onChanged: (next) => setState(() {
                  _tested = next;
                  _outcomeError = null;
                }),
              ),
              if (_tested) ...[
                const SizedBox(height: Spacing.sm),
                Text(
                  'What actually happened?',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: Spacing.sm),
                _textField(
                  controller: _outcome,
                  label: 'What happened',
                  error: _outcomeError,
                  onChanged: () {
                    if (_outcomeError != null) {
                      setState(() => _outcomeError = null);
                    }
                  },
                ),
                const SizedBox(height: Spacing.xl),
                Text(
                  'Was your prediction right?',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: Spacing.sm),
                ChoiceBoxes<PredictionRight>(
                  options: _rightOptions,
                  value: _right,
                  onChanged: (next) => setState(() => _right = next),
                ),
              ],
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

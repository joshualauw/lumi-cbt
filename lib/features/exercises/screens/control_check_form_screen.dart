import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/choice_boxes.dart';
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/control_check_answers.dart';
import '../logic/exercise_keys.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_form_loader.dart';
import '../widgets/saved_sheet.dart';

const _savedMessage =
    'Now that you have thought about what is in your control, how strongly do '
    'you believe this thought?';

const _options = [
  ChoiceOption(ControlLevel.inControl, 'In my control'),
  ChoiceOption(ControlLevel.partly, 'Partly'),
  ChoiceOption(ControlLevel.outside, 'Outside my control'),
];

/// Control check on one thought: how much of it is in the user's control,
/// why, and, when part of it is not, what could help them let go. Starts from
/// the saved Control check when there is one.
class ControlCheckFormScreen extends StatelessWidget {
  const ControlCheckFormScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseFormLoader<ControlCheckAnswers>(
      thoughtId: thoughtId,
      exerciseName: 'Control check',
      recordProvider: controlCheckRecordProvider.call,
      builder: (thought, record) => _ControlCheckForm(
        thought: thought,
        initial: record ?? ControlCheckAnswers.empty,
        hasSavedRecord: record != null,
      ),
    );
  }
}

class _ControlCheckForm extends ConsumerStatefulWidget {
  const _ControlCheckForm({
    required this.thought,
    required this.initial,
    required this.hasSavedRecord,
  });

  final ThoughtSummary thought;
  final ControlCheckAnswers initial;
  final bool hasSavedRecord;

  @override
  ConsumerState<_ControlCheckForm> createState() => _ControlCheckFormState();
}

class _ControlCheckFormState extends ConsumerState<_ControlCheckForm> {
  late final TextEditingController _reason;
  late final TextEditingController _letGo;
  late ControlLevel? _control;
  String? _choiceError;
  bool _saving = false;

  /// The let-go field is for the part the user cannot control.
  bool get _showLetGo =>
      _control == ControlLevel.partly || _control == ControlLevel.outside;

  @override
  void initState() {
    super.initState();
    _control = widget.initial.control;
    _reason = TextEditingController(text: widget.initial.reason);
    _letGo = TextEditingController(text: widget.initial.letGo);
  }

  @override
  void dispose() {
    _reason.dispose();
    _letGo.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final result = validateControlCheck(
      control: _control,
      reason: _reason.text,
      letGo: _letGo.text,
    );
    final data = result.data;
    if (data == null) {
      setState(() => _choiceError = result.choiceError);
      return;
    }

    setState(() {
      _choiceError = null;
      _saving = true;
    });
    await ref
        .read(exerciseRecordsDaoProvider)
        .saveRecord(
          thoughtId: widget.thought.id,
          exercise: ExerciseKeys.controlCheck,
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
      exerciseKey: ExerciseKeys.controlCheck,
      pickRoute: '/exercises/control-check/pick',
      title: 'Delete this Control check?',
      message:
          'Your choice and what you wrote are deleted. The thought stays. '
          'This cannot be undone.',
    );
  }

  Widget _textField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Control check'),
        actions: [
          if (widget.hasSavedRecord)
            DeleteIconButton(
              tooltip: 'Delete Control check',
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
                'Is this in your control?',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: Spacing.sm),
              ChoiceBoxes<ControlLevel>(
                options: _options,
                value: _control,
                onChanged: (next) => setState(() {
                  _control = next;
                  _choiceError = null;
                }),
              ),
              if (_choiceError case final message?)
                Padding(
                  padding: const EdgeInsets.only(top: Spacing.sm),
                  child: Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: Spacing.xl),
              Text('Why?', style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              _textField(controller: _reason, label: 'Reason'),
              if (_showLetGo) ...[
                const SizedBox(height: Spacing.xl),
                Text(
                  "What could help me let go of the part I can't control?",
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: Spacing.sm),
                _textField(controller: _letGo, label: 'Letting go'),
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

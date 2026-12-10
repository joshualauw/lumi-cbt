import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/brace_yourself_answers.dart';
import '../logic/exercise_keys.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_info_button.dart';
import '../widgets/exercise_form_loader.dart';
import '../widgets/saved_sheet.dart';

const _savedMessage =
    'Now that you have braced yourself, how strongly do you believe this '
    'thought?';

/// Brace yourself on one thought: what the user will do if forced into the
/// situation again, and the worst, best and most likely thing that could
/// happen. Starts from the saved Brace yourself when there is one.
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
  late final TextEditingController _worst;
  late final TextEditingController _best;
  late final TextEditingController _likely;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _action = TextEditingController(text: initial.action);
    _worst = TextEditingController(text: initial.worst);
    _best = TextEditingController(text: initial.best);
    _likely = TextEditingController(text: initial.likely);
  }

  @override
  void dispose() {
    _action.dispose();
    _worst.dispose();
    _best.dispose();
    _likely.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;

    final data = cleanBraceYourself(
      action: _action.text,
      worst: _worst.text,
      best: _best.text,
      likely: _likely.text,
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
      exerciseKey: ExerciseKeys.braceYourself,
      pickRoute: '/exercises/brace-yourself/pick',
      title: 'Delete this Brace yourself?',
      message:
          'Your answers are deleted. The thought stays. This cannot be undone.',
    );
  }

  /// A question over its multi-line field. The hint, when there is one,
  /// sits between them.
  Widget _question({
    required String question,
    required TextEditingController controller,
    required String label,
    String? hint,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(question, style: theme.textTheme.titleMedium),
        if (hint != null) ...[
          const SizedBox(height: Spacing.xs),
          Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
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
        title: const Text('Brace yourself'),
        actions: [
          const ExerciseInfoButton(braceYourselfExercise),
          if (widget.hasSavedRecord)
            DeleteIconButton(
              tooltip: 'Delete Brace yourself',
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
              _question(
                question:
                    'What will you do if you are forced into this situation '
                    'again?',
                hint: 'Something small you could do or tell yourself.',
                controller: _action,
                label: 'Action',
              ),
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

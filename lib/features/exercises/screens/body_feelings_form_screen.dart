import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/choice_boxes.dart';
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../logic/body_feelings_answers.dart';
import '../logic/exercise_keys.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_form_loader.dart';
import '../widgets/pill_chips.dart';
import '../widgets/saved_sheet.dart';

const _savedMessage =
    'Now that you have noticed how it feels in your body, how strongly do you '
    'believe this thought?';

final List<ChoiceOption<BodyPlace>> _placeOptions = [
  for (final place in BodyPlace.values) ChoiceOption(place, place.label),
];

final List<ChoiceOption<BodyStrength>> _strengthOptions = [
  for (final strength in BodyStrength.values)
    ChoiceOption(strength, strength.label),
];

/// Body feelings on one thought: where in the body it is felt, what it feels
/// like there, how strong it is and a note. Starts from the saved Body
/// feelings when there is one.
class BodyFeelingsFormScreen extends StatelessWidget {
  const BodyFeelingsFormScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseFormLoader<BodyFeelingsAnswers>(
      thoughtId: thoughtId,
      exerciseName: 'Body feelings',
      recordProvider: bodyFeelingsRecordProvider.call,
      builder: (thought, record) => _BodyFeelingsForm(
        thought: thought,
        initial: record ?? BodyFeelingsAnswers.empty,
        hasSavedRecord: record != null,
      ),
    );
  }
}

class _BodyFeelingsForm extends ConsumerStatefulWidget {
  const _BodyFeelingsForm({
    required this.thought,
    required this.initial,
    required this.hasSavedRecord,
  });

  final ThoughtSummary thought;
  final BodyFeelingsAnswers initial;
  final bool hasSavedRecord;

  @override
  ConsumerState<_BodyFeelingsForm> createState() => _BodyFeelingsFormState();
}

class _BodyFeelingsFormState extends ConsumerState<_BodyFeelingsForm> {
  late final Set<BodyPlace> _places;

  // A controller is made the first time a place is chosen. It keeps its text
  // while the place is unchosen and the form is open, so choosing it again
  // brings the text back; only chosen places are saved.
  final Map<BodyPlace, TextEditingController> _texts = {};
  late BodyStrength? _strength;
  String? _placesError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _places = {for (final p in initial.places) p.place};
    for (final p in initial.places) {
      _texts[p.place] = TextEditingController(text: p.text);
    }
    _strength = initial.strength;
  }

  @override
  void dispose() {
    for (final controller in _texts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _togglePlace(BodyPlace place) {
    setState(() {
      _placesError = null;
      if (!_places.remove(place)) {
        _places.add(place);
        _texts.putIfAbsent(place, TextEditingController.new);
      }
    });
  }

  Future<void> _save() async {
    if (_saving) return;

    final result = validateBodyFeelings(
      places: _places,
      texts: {for (final e in _texts.entries) e.key: e.value.text},
      strength: _strength,
    );
    final data = result.data;
    if (data == null) {
      setState(() => _placesError = result.placesError);
      return;
    }

    setState(() {
      _placesError = null;
      _saving = true;
    });
    await ref
        .read(exerciseRecordsDaoProvider)
        .saveRecord(
          thoughtId: widget.thought.id,
          exercise: ExerciseKeys.bodyFeelings,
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
      exerciseKey: ExerciseKeys.bodyFeelings,
      pickRoute: '/exercises/body-feelings/pick',
      title: 'Delete this Body feelings?',
      message:
          'Your places and what you wrote are deleted. The thought stays. '
          'This cannot be undone.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Body feelings'),
        actions: [
          if (widget.hasSavedRecord)
            DeleteIconButton(
              tooltip: 'Delete Body feelings',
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
              Text('Where do you feel it?', style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              PillChips<BodyPlace>(
                options: _placeOptions,
                selected: _places.toList(),
                onToggle: _togglePlace,
              ),
              if (_placesError case final message?)
                Padding(
                  padding: const EdgeInsets.only(top: Spacing.sm),
                  child: Text(
                    message,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                ),
              for (final place in BodyPlace.values)
                if (_places.contains(place)) ...[
                  const SizedBox(height: Spacing.lg),
                  TextField(
                    controller: _texts[place],
                    minLines: 2,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      labelText: place.lead,
                      alignLabelWithHint: true,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ],
              const SizedBox(height: Spacing.xl),
              Text('How strong is it?', style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              ChoiceBoxes<BodyStrength>(
                options: _strengthOptions,
                value: _strength,
                onChanged: (next) => setState(() => _strength = next),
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

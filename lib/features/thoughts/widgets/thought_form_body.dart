import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_input.dart';
import 'rating_picker.dart';

/// The fields of the thought form with its Save button: situation, anxious
/// thought, the belief rating slider (capture only) and a full-width Save. It
/// has no screen around it, so the capture screen, the edit screen and an
/// exercise's picker can each put it where they need it.
///
/// Editing hides the rating. The body keeps the typed text, the chosen rating,
/// the validation errors and whether a save is running; [onSavingChanged]
/// reports that last part for a screen that wants to lock other actions.
class ThoughtFormBody extends StatefulWidget {
  /// Capture: situation, anxious thought and a belief rating.
  const ThoughtFormBody.create({
    super.key,
    required Future<void> Function(NewThoughtInput input) this.onCreate,
    this.onSavingChanged,
  }) : onEdit = null,
       initial = null;

  /// Edit: the two text fields only, starting from [initial]. Editing never
  /// changes the rating, so it is neither shown nor submitted.
  const ThoughtFormBody.edit({
    super.key,
    required ThoughtText this.initial,
    required Future<void> Function(ThoughtText input) this.onEdit,
    this.onSavingChanged,
  }) : onCreate = null;

  final Future<void> Function(NewThoughtInput input)? onCreate;
  final Future<void> Function(ThoughtText input)? onEdit;
  final ThoughtText? initial;
  final ValueChanged<bool>? onSavingChanged;

  bool get isCreate => onCreate != null;

  @override
  State<ThoughtFormBody> createState() => _ThoughtFormBodyState();
}

class _ThoughtFormBodyState extends State<ThoughtFormBody> {
  late final TextEditingController _situation;
  late final TextEditingController _anxiousThought;
  // No rating is chosen until the user moves the slider.
  int? _rating;
  ThoughtFieldErrors _errors = const {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _situation = TextEditingController(text: widget.initial?.situation ?? '');
    _anxiousThought = TextEditingController(
      text: widget.initial?.anxiousThought ?? '',
    );
  }

  @override
  void dispose() {
    _situation.dispose();
    _anxiousThought.dispose();
    super.dispose();
  }

  void _setSaving(bool saving) {
    setState(() {
      _saving = saving;
      if (saving) _errors = const {};
    });
    widget.onSavingChanged?.call(saving);
  }

  Future<void> _save() async {
    if (_saving) return;

    final onCreate = widget.onCreate;
    final onEdit = widget.onEdit;
    if (onCreate != null) {
      final result = validateNewThought(
        situation: _situation.text,
        anxiousThought: _anxiousThought.text,
        rating: _rating,
      );
      final data = result.data;
      if (data == null) {
        setState(() => _errors = result.errors);
        return;
      }
      _setSaving(true);
      await onCreate(data);
    } else if (onEdit != null) {
      final result = validateThoughtText(
        situation: _situation.text,
        anxiousThought: _anxiousThought.text,
      );
      final data = result.data;
      if (data == null) {
        setState(() => _errors = result.errors);
        return;
      }
      _setSaving(true);
      await onEdit(data);
    }

    if (mounted) _setSaving(false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _situation,
          minLines: 3,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            labelText: 'Situation',
            hintText: 'What was happening?',
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
            errorText: _errors[ThoughtField.situation],
          ),
        ),
        const SizedBox(height: Spacing.lg),
        TextField(
          controller: _anxiousThought,
          minLines: 3,
          maxLines: null,
          textCapitalization: TextCapitalization.sentences,
          keyboardType: TextInputType.multiline,
          decoration: InputDecoration(
            labelText: 'Anxious thought',
            hintText: 'What went through your mind?',
            alignLabelWithHint: true,
            border: const OutlineInputBorder(),
            errorText: _errors[ThoughtField.anxiousThought],
          ),
        ),
        if (widget.isCreate) ...[
          const SizedBox(height: Spacing.xl),
          Text(
            'How strongly do you believe it right now?',
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: Spacing.sm),
          RatingPicker(
            value: _rating,
            onChanged: (next) => setState(() {
              _rating = next;
              // Choosing a rating clears its "choose a rating" error.
              _errors = {..._errors}..remove(ThoughtField.rating);
            }),
          ),
          if (_errors[ThoughtField.rating] case final message?)
            Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
        ],
        const SizedBox(height: Spacing.xl),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

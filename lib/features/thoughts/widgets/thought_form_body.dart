import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_input.dart';
import 'happened_at_field.dart';
import 'rating_picker.dart';

/// The thought's form fields and Save button, without a screen, so capture, edit
/// and the exercise picker share it. Editing hides the rating; [onSavingChanged]
/// reports when a save runs.
class ThoughtFormBody extends StatefulWidget {
  const ThoughtFormBody.create({
    super.key,
    required Future<void> Function(NewThoughtInput input) this.onCreate,
    this.onSavingChanged,
    this.now = DateTime.now,
  }) : onEdit = null,
       initial = null;

  /// Edit: the two text fields and when it happened, starting from
  /// [initial]. Editing never changes the rating, so it is neither shown nor
  /// submitted.
  const ThoughtFormBody.edit({
    super.key,
    required ThoughtText this.initial,
    required Future<void> Function(ThoughtText input) this.onEdit,
    this.onSavingChanged,
    this.now = DateTime.now,
  }) : onCreate = null;

  final Future<void> Function(NewThoughtInput input)? onCreate;
  final Future<void> Function(ThoughtText input)? onEdit;
  final ThoughtText? initial;
  final ValueChanged<bool>? onSavingChanged;

  /// The clock: capture starts "when it happened" at this moment, and it is
  /// the limit for the future check. Tests pass a fixed one.
  final DateTime Function() now;

  bool get isCreate => onCreate != null;

  @override
  State<ThoughtFormBody> createState() => _ThoughtFormBodyState();
}

class _ThoughtFormBodyState extends State<ThoughtFormBody> {
  late final TextEditingController _situation;
  late final TextEditingController _anxiousThought;
  late int _happenedAt;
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
    _happenedAt =
        widget.initial?.happenedAt ?? widget.now().millisecondsSinceEpoch;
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
        happenedAt: _happenedAt,
        rating: _rating,
        now: widget.now().millisecondsSinceEpoch,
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
        happenedAt: _happenedAt,
        now: widget.now().millisecondsSinceEpoch,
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
        const SizedBox(height: Spacing.lg),
        HappenedAtField(
          value: _happenedAt,
          errorText: _errors[ThoughtField.happenedAt],
          now: widget.now,
          onChanged: (next) => setState(() {
            _happenedAt = next;
            _errors = {..._errors}..remove(ThoughtField.happenedAt);
          }),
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

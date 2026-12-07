import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_input.dart';
import 'rating_picker.dart';

/// One form for capturing and editing a thought. Editing hides the rating.
class ThoughtForm extends StatefulWidget {
  /// Capture: situation, anxious thought and a belief rating.
  const ThoughtForm.create({
    super.key,
    required Future<void> Function(NewThoughtInput input) this.onCreate,
    required this.onCancel,
  }) : onEdit = null,
       initial = null;

  /// Edit: the two text fields only, starting from [initial]. Editing never
  /// changes the rating, so it is neither shown nor submitted.
  const ThoughtForm.edit({
    super.key,
    required ThoughtText this.initial,
    required Future<void> Function(ThoughtText input) this.onEdit,
    required this.onCancel,
  }) : onCreate = null;

  final Future<void> Function(NewThoughtInput input)? onCreate;
  final Future<void> Function(ThoughtText input)? onEdit;
  final ThoughtText? initial;
  final VoidCallback onCancel;

  bool get isCreate => onCreate != null;

  @override
  State<ThoughtForm> createState() => _ThoughtFormState();
}

class _ThoughtFormState extends State<ThoughtForm> {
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
      setState(() {
        _errors = const {};
        _saving = true;
      });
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
      setState(() {
        _errors = const {};
        _saving = true;
      });
      await onEdit(data);
    }

    if (mounted) setState(() => _saving = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCreate ? 'New thought' : 'Edit thought'),
        actions: [
          TextButton(onPressed: widget.onCancel, child: const Text('Cancel')),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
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

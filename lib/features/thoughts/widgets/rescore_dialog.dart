import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../providers/thought_providers.dart';
import 'rating_picker.dart';

/// Opens the rescore dialog for [thought]. Returns true only when a new
/// rating was saved; the caller decides where to go next.
Future<bool> showRescoreDialog(
  BuildContext context, {
  required ThoughtSummary thought,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _RescoreDialog(thought: thought),
  );
  return saved ?? false;
}

class _RescoreDialog extends ConsumerStatefulWidget {
  const _RescoreDialog({required this.thought});

  final ThoughtSummary thought;

  @override
  ConsumerState<_RescoreDialog> createState() => _RescoreDialogState();
}

class _RescoreDialogState extends ConsumerState<_RescoreDialog> {
  late int _value = widget.thought.currentRating.clamp(1, 10);
  bool _saving = false;

  bool get _canSave => !_saving && _value != widget.thought.currentRating;

  Future<void> _save() async {
    setState(() => _saving = true);
    await ref
        .read(thoughtsDaoProvider)
        .addRating(thoughtId: widget.thought.id, value: _value);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Rescore'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.thought.anxiousThought,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: Spacing.lg),
              Text(
                'How strongly do you believe it now?',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: Spacing.sm),
              RatingPicker(
                value: _value,
                previousValue: widget.thought.currentRating,
                minValue: 1,
                showBeliefBand: true,
                lowLabel: '1 = comfortable',
                highLabel: '10 = unapproachable',
                onChanged: (next) => setState(() => _value = next),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _canSave ? _save : null,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

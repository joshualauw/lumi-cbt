import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/rating_picker.dart';
import '../providers/exposure_providers.dart';

/// Opens the How did it go? dialog for [thoughtId] on [day] (`YYYY-MM-DD`):
/// a score from 0 to 10 and a note. With [existing] it starts from the saved
/// score and note. Returns true only when the exposure was saved.
Future<bool> showExposureDialog(
  BuildContext context, {
  required int thoughtId,
  required String situation,
  required String anxiousThought,
  required String day,
  Exposure? existing,
}) async {
  final saved = await showDialog<bool>(
    context: context,
    builder: (_) => _ExposureDialog(
      thoughtId: thoughtId,
      situation: situation,
      anxiousThought: anxiousThought,
      day: day,
      existing: existing,
    ),
  );
  return saved ?? false;
}

class _ExposureDialog extends ConsumerStatefulWidget {
  const _ExposureDialog({
    required this.thoughtId,
    required this.situation,
    required this.anxiousThought,
    required this.day,
    required this.existing,
  });

  final int thoughtId;
  final String situation;
  final String anxiousThought;
  final String day;
  final Exposure? existing;

  @override
  ConsumerState<_ExposureDialog> createState() => _ExposureDialogState();
}

class _ExposureDialogState extends ConsumerState<_ExposureDialog> {
  // Null until the slider is moved, so 0 is a real choice.
  late int? _score = widget.existing?.score;
  late final TextEditingController _note = TextEditingController(
    text: widget.existing?.note ?? '',
  );
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final score = _score;
    if (score == null || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(exposuresDaoProvider)
          .saveExposure(
            thoughtId: widget.thoughtId,
            day: widget.day,
            score: score,
            note: _note.text.trim(),
          );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      // The thought may be gone; treat it like a cancel.
      if (mounted) Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AlertDialog(
      title: const Text('How did it go?'),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                widget.situation,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Spacing.xs),
              Text(widget.anxiousThought, style: theme.textTheme.bodyLarge),
              const SizedBox(height: Spacing.lg),
              RatingPicker(
                value: _score,
                onChanged: (next) => setState(() => _score = next),
                lowLabel: '0 = badly',
                highLabel: '10 = great',
                semanticLabel: 'Score',
                unsetHint: 'Move the slider to choose a score',
              ),
              const SizedBox(height: Spacing.lg),
              TextField(
                controller: _note,
                minLines: 3,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Note (optional)',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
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
          onPressed: _score == null || _saving ? null : _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/positive_goals.dart';

/// Opens the single-field goal dialog and returns the trimmed goal title, or
/// null on Cancel, a tap outside, or Back.
Future<String?> showPositiveGoalDialog(
  BuildContext context, {
  required String heading,
  String? initial,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => _PositiveGoalDialog(heading: heading, initial: initial),
  );
}

class _PositiveGoalDialog extends StatefulWidget {
  const _PositiveGoalDialog({required this.heading, this.initial});

  final String heading;
  final String? initial;

  @override
  State<_PositiveGoalDialog> createState() => _PositiveGoalDialogState();
}

class _PositiveGoalDialogState extends State<_PositiveGoalDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final error = positiveGoalTitleError(_controller.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.heading),
      content: SizedBox(
        width: double.maxFinite,
        child: Padding(
          padding: const EdgeInsets.only(top: Spacing.xs),
          child: TextField(
            controller: _controller,
            autofocus: true,
            minLines: 1,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _save(),
            decoration: InputDecoration(
              labelText: 'Goal',
              border: const OutlineInputBorder(),
              errorText: _error,
            ),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

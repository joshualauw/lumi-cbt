import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/coping_method_input.dart';

/// Opens the coping method dialog and returns what the user saved, or null on
/// Cancel, a tap outside or Back. [heading] is the title ("Add coping method"
/// or "Edit coping method"); [initial] fills the fields when editing.
Future<CopingMethodInput?> showCopingMethodDialog(
  BuildContext context, {
  required String heading,
  CopingMethodInput? initial,
}) {
  return showDialog<CopingMethodInput>(
    context: context,
    builder: (_) => _CopingMethodDialog(heading: heading, initial: initial),
  );
}

class _CopingMethodDialog extends StatefulWidget {
  const _CopingMethodDialog({required this.heading, this.initial});

  final String heading;
  final CopingMethodInput? initial;

  @override
  State<_CopingMethodDialog> createState() => _CopingMethodDialogState();
}

class _CopingMethodDialogState extends State<_CopingMethodDialog> {
  late final TextEditingController _name;
  late final TextEditingController _details;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.initial?.name ?? '');
    _details = TextEditingController(text: widget.initial?.details ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _details.dispose();
    super.dispose();
  }

  void _save() {
    final error = copingMethodNameError(_name.text);
    if (error != null) {
      setState(() => _nameError = error);
      return;
    }
    Navigator.of(context).pop(
      CopingMethodInput(name: _name.text.trim(), details: _details.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.heading),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Room above the field for its floating label.
              const SizedBox(height: Spacing.xs),
              TextField(
                controller: _name,
                maxLines: 1,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Coping method',
                  border: const OutlineInputBorder(),
                  errorText: _nameError,
                ),
                onChanged: (_) {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              const SizedBox(height: Spacing.lg),
              TextField(
                controller: _details,
                minLines: 3,
                maxLines: null,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: 'Details',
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
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

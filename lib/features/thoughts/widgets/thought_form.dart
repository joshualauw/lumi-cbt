import 'package:material_ui/material_ui.dart';

import '../../../db/tables/thoughts.dart' show ThoughtPriority;
import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../logic/thought_input.dart';
import 'thought_form_body.dart';

/// One screen for capturing and editing a thought: an app bar and a scroll
/// view around [ThoughtFormBody]. Editing hides the rating.
class ThoughtForm extends StatefulWidget {
  const ThoughtForm.create({
    super.key,
    required Future<void> Function(NewThoughtInput input) this.onCreate,
    required VoidCallback this.onCancel,
    this.now = DateTime.now,
  }) : onEdit = null,
       onDelete = null,
       initial = null,
       initialPriority = null;

  /// Edit: the two texts, when it happened and the priority, starting from
  /// [initial] and [initialPriority] (null for an older thought).
  /// Editing never changes the rating, so it is neither shown nor submitted.
  /// The app bar has the trash icon (it calls [onDelete]) where capture has
  /// Cancel; leaving without saving is the back arrow.
  const ThoughtForm.edit({
    super.key,
    required ThoughtText this.initial,
    required this.initialPriority,
    required Future<void> Function(ThoughtEdit input) this.onEdit,
    required VoidCallback this.onDelete,
    this.now = DateTime.now,
  }) : onCreate = null,
       onCancel = null;

  final Future<void> Function(NewThoughtInput input)? onCreate;
  final Future<void> Function(ThoughtEdit input)? onEdit;
  final ThoughtText? initial;
  final ThoughtPriority? initialPriority;

  final DateTime Function() now;

  final VoidCallback? onCancel;
  final VoidCallback? onDelete;

  bool get isCreate => onCreate != null;

  @override
  State<ThoughtForm> createState() => _ThoughtFormState();
}

class _ThoughtFormState extends State<ThoughtForm> {
  bool _saving = false;

  void _onSavingChanged(bool saving) {
    if (mounted) setState(() => _saving = saving);
  }

  @override
  Widget build(BuildContext context) {
    final create = widget.onCreate;
    final edit = widget.onEdit;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isCreate ? 'New thought' : 'Edit thought'),
        actions: [
          if (widget.isCreate)
            TextButton(onPressed: widget.onCancel, child: const Text('Cancel'))
          else
            DeleteIconButton(
              tooltip: 'Delete thought',
              onPressed: _saving ? null : widget.onDelete,
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: create != null
              ? ThoughtFormBody.create(
                  onCreate: create,
                  onSavingChanged: _onSavingChanged,
                  now: widget.now,
                )
              : ThoughtFormBody.edit(
                  initial: widget.initial!,
                  initialPriority: widget.initialPriority,
                  onEdit: edit!,
                  onSavingChanged: _onSavingChanged,
                  now: widget.now,
                ),
        ),
      ),
    );
  }
}

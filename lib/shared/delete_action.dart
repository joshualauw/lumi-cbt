import 'package:material_ui/material_ui.dart';

/// The trash icon every delete uses, in app bars and in menus.
const IconData deleteIcon = Icons.delete_outline;

/// The trash icon button for a screen's app bar. Put it in `AppBar.actions`,
/// which places it at the top right. [tooltip] is also its accessible name
/// and should say what is deleted (for example "Delete Detective").
class DeleteIconButton extends StatelessWidget {
  const DeleteIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: const Icon(deleteIcon),
    );
  }
}

/// Asks the user to confirm a delete. Returns true only when they choose
/// Delete; Cancel, tapping outside and going back all return false, so
/// nothing is deleted unless they confirm.
///
/// [title] and [message] name what is deleted and say it cannot be undone.
/// The same delete started from a trash icon and from a menu must pass the
/// same strings, so the user sees the same confirmation.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

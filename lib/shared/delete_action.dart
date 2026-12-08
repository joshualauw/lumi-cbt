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

/// Returns true only when the user taps Delete; Cancel, tapping outside and going
/// back return false. Pass the same title and message from every entry point to
/// one delete, so the confirmation matches.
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

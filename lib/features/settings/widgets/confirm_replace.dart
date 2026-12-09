import 'package:material_ui/material_ui.dart';

/// Asks before an import replaces everything. Returns true only when the user
/// taps Replace; Cancel, tapping outside and going back return false.
Future<bool> confirmReplace(
  BuildContext context, {
  required String fileName,
  required int thoughtCount,
}) async {
  final thoughts = thoughtCount == 1 ? '1 thought' : '$thoughtCount thoughts';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Replace everything?'),
      content: Text(
        'Your current data will be replaced by the $thoughts in $fileName. '
        'This cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Replace'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

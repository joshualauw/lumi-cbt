import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/widgets/rescore_dialog.dart';
import 'saved_checkmark.dart';

/// Shows the sheet that follows a saved exercise and then leaves for
/// Thoughts. Not now and every dismissal open Thoughts. Rescore now closes
/// the sheet, opens the rescore dialog, and a saved rescore opens the
/// thought's detail. [message] is written for the exercise.
Future<void> showExerciseSavedSheet(
  BuildContext context, {
  required ThoughtSummary thought,
  required String message,
}) async {
  final rescore = await showModalBottomSheet<bool>(
    context: context,
    isDismissible: true,
    enableDrag: true,
    showDragHandle: true,
    builder: (sheetContext) => SavedSheet(message: message),
  );
  if (!context.mounted) return;

  final router = GoRouter.of(context);
  final saved =
      rescore == true && await showRescoreDialog(context, thought: thought);
  router.go('/thoughts');
  if (!saved) return;
  // Push once the list is in place, so Back from the detail lands on it.
  await WidgetsBinding.instance.endOfFrame;
  router.push('/thoughts/${thought.id}');
}

/// The sheet's content. Pops true for "Rescore now", false for "Not now".
class SavedSheet extends StatelessWidget {
  const SavedSheet({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          0,
          Spacing.lg,
          Spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: SavedCheckmark()),
            const SizedBox(height: Spacing.lg),
            Text(
              'Saved',
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: Spacing.sm),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Rescore now'),
            ),
            const SizedBox(height: Spacing.sm),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Not now'),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../logic/thought_delete.dart';
import '../providers/thought_providers.dart';

/// Asks with the thought's confirmation, then deletes it. Every screen that
/// deletes a thought calls this, so the confirmation is always the same.
/// Returns whether it deleted.
Future<bool> confirmAndDeleteThought(
  BuildContext context,
  WidgetRef ref,
  int thoughtId,
) async {
  final confirmed = await confirmDelete(
    context,
    title: deleteThoughtTitle,
    message: deleteThoughtMessage,
  );
  if (!confirmed) return false;
  await ref.read(thoughtsDaoProvider).deleteThought(thoughtId);
  return true;
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../diary/logic/diary_day.dart';
import '../providers/exposure_providers.dart';

/// Asks for confirmation and deletes [exposureId] when confirmed. Returns true
/// only if the exposure was deleted.
Future<bool> confirmAndDeleteExposure(
  BuildContext context,
  WidgetRef ref, {
  required int exposureId,
  required DateTime day,
}) async {
  final confirmed = await confirmDelete(
    context,
    title: 'Delete this exposure?',
    message:
        'The exposure for ${formatDayShort(day)} will be deleted. This '
        'cannot be undone.',
  );
  if (!confirmed) return false;
  await ref.read(exposuresDaoProvider).deleteExposure(exposureId);
  return true;
}

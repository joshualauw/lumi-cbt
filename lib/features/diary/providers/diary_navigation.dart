import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'diary_providers.dart';

/// Opens the Diary on [day]: its month is shown and the day is selected. The
/// view is set first, so the Diary is already on the right day when it builds.
void showDiaryDay(BuildContext context, WidgetRef ref, DateTime day) {
  ref.read(diaryViewProvider.notifier).showDay(day);
  context.go('/diary');
}

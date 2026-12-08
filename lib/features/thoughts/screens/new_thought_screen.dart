import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/navigation.dart';
import '../providers/thought_providers.dart';
import '../widgets/thought_form.dart';

/// Capture form. Saving returns to the Thoughts list; cancelling saves
/// nothing.
class NewThoughtScreen extends ConsumerWidget {
  const NewThoughtScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ThoughtForm.create(
      onCreate: (input) async {
        await ref
            .read(thoughtsDaoProvider)
            .createThought(
              situation: input.situation,
              anxiousThought: input.anxiousThought,
              happenedAt: input.happenedAt,
              rating: input.rating,
              priority: input.priority,
            );
        if (context.mounted) context.go('/thoughts');
      },
      onCancel: () => popOrGo(context, '/thoughts'),
    );
  }
}

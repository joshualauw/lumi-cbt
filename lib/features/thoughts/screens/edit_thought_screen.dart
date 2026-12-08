import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/navigation.dart';
import '../logic/thought_input.dart';
import '../providers/thought_providers.dart';
import '../widgets/delete_thought.dart';
import '../widgets/thought_form.dart';

/// Edit form for a thought. Saving or leaving returns to the screen that
/// opened it. An unknown or deleted thought closes the screen.
class EditThoughtScreen extends ConsumerWidget {
  const EditThoughtScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(thoughtProvider(thoughtId), (_, next) {
      if (next.hasValue && next.value == null) {
        popOrGo(context, '/thoughts');
      }
    });

    return ref
        .watch(thoughtProvider(thoughtId))
        .when(
          data: (thought) {
            if (thought == null) return const Scaffold();
            return ThoughtForm.edit(
              key: ValueKey(thoughtId),
              initial: ThoughtText(
                situation: thought.situation,
                anxiousThought: thought.anxiousThought,
                happenedAt: thought.happenedAt,
              ),
              initialPriority: thought.priority,
              onEdit: (input) async {
                await ref
                    .read(thoughtsDaoProvider)
                    .updateThoughtText(
                      thoughtId,
                      situation: input.situation,
                      anxiousThought: input.anxiousThought,
                      happenedAt: input.happenedAt,
                      priority: input.priority,
                    );
                if (context.mounted) popOrGo(context, '/thoughts');
              },
              // The screen closes itself once the thought is gone.
              onDelete: () => confirmAndDeleteThought(context, ref, thoughtId),
            );
          },
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Scaffold(
            body: Center(child: Text('Could not open this thought.')),
          ),
        );
  }
}

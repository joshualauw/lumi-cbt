import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../shared/navigation.dart';
import '../logic/thought_delete.dart';
import '../logic/thought_input.dart';
import '../providers/thought_providers.dart';
import '../widgets/thought_form.dart';

/// Edit form for a thought's situation and anxious thought, opened from the
/// card menu. Saving returns to the Thoughts list; leaving with the back arrow
/// keeps the old text. The trash icon deletes the thought after a
/// confirmation. An unknown or deleted thought closes the screen.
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
              onEdit: (input) async {
                await ref
                    .read(thoughtsDaoProvider)
                    .updateThoughtText(
                      thoughtId,
                      situation: input.situation,
                      anxiousThought: input.anxiousThought,
                      happenedAt: input.happenedAt,
                    );
                if (context.mounted) popOrGo(context, '/thoughts');
              },
              onDelete: () async {
                final confirmed = await confirmDelete(
                  context,
                  title: deleteThoughtTitle,
                  message: deleteThoughtMessage,
                );
                if (!confirmed) return;
                // The screen closes itself once the thought is gone.
                await ref.read(thoughtsDaoProvider).deleteThought(thoughtId);
              },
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

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/navigation.dart';
import '../logic/thought_input.dart';
import '../providers/thought_providers.dart';
import '../widgets/thought_form.dart';

/// Edit form for a thought's situation and anxious thought. Saving returns to
/// the detail; cancelling keeps the old text. An unknown or deleted thought
/// closes the screen.
class EditThoughtScreen extends ConsumerWidget {
  const EditThoughtScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detailPath = '/thoughts/$thoughtId';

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
              ),
              onEdit: (input) async {
                await ref
                    .read(thoughtsDaoProvider)
                    .updateThoughtText(
                      thoughtId,
                      situation: input.situation,
                      anxiousThought: input.anxiousThought,
                    );
                if (context.mounted) popOrGo(context, detailPath);
              },
              onCancel: () => popOrGo(context, detailPath),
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

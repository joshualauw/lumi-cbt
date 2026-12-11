import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../logic/people_around_me.dart';
import '../providers/supplement_providers.dart';
import '../widgets/person_card.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/supplement_info_button.dart';

/// People around me: saved people grouped under Family, Friends, Work,
/// Community, and Others (hiding empty groups), newest first within each group.
class PeopleAroundMeScreen extends ConsumerWidget {
  const PeopleAroundMeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final people = ref.watch(peopleAroundMeProvider).value;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Future<void> deletePerson(PersonEntry person) async {
      final confirmed = await confirmDelete(
        context,
        title: 'Delete person?',
        message: '“${person.name}” will be deleted. This cannot be undone.',
      );
      if (!confirmed) return;
      await ref.read(supplementItemsDaoProvider).deleteItem(person.id);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('People around me'),
        actions: const [SupplementInfoButton(peopleAroundMeSupplement)],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add person',
        onPressed: () => context.push('/supplements/people-around-me/open/add'),
        child: const Icon(Icons.add),
      ),
      body: people == null
          ? const SizedBox.shrink()
          : people.isEmpty
          ? const _EmptyPeople()
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                Spacing.lg,
                Spacing.lg,
                Spacing.lg,
                Spacing.lg + 56 + Spacing.lg,
              ),
              children: [
                for (final section in _grouped(people).indexed) ...[
                  if (section.$1 > 0) const SizedBox(height: Spacing.xl),
                  Text(
                    section.$2.group.label,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(height: Spacing.sm),
                  for (var i = 0; i < section.$2.entries.length; i++) ...[
                    if (i > 0) const SizedBox(height: Spacing.sm),
                    PersonCard(
                      person: section.$2.entries[i],
                      onEdit: () => context.push(
                        '/supplements/people-around-me/open/'
                        '${section.$2.entries[i].id}/edit',
                      ),
                      onDelete: () => deletePerson(section.$2.entries[i]),
                    ),
                  ],
                ],
              ],
            ),
    );
  }

  List<({PersonGroup group, List<PersonEntry> entries})> _grouped(
    List<PersonEntry> people,
  ) {
    final sections = <({PersonGroup group, List<PersonEntry> entries})>[];
    for (final group in PersonGroup.values) {
      final entries = [
        for (final p in people)
          if (p.group == group) p,
      ];
      if (entries.isNotEmpty) {
        sections.add((group: group, entries: entries));
      }
    }
    return sections;
  }
}

class _EmptyPeople extends StatelessWidget {
  const _EmptyPeople();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Text(
          'No one added yet. Add people in your life and how easy it feels '
          'to talk with them.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}

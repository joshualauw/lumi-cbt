import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/edit_action.dart';
import '../../../theme/spacing.dart';
import '../logic/knowing_yourself.dart';
import '../providers/supplement_providers.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/supplement_info_button.dart';
import '../widgets/wrapping_title_app_bar.dart';

/// Read-only view of Knowing yourself: Good, Neutral, and Bad sections in
/// fixed order, keeping empty sections visible with muted copy when at least
/// one entry is saved.
class KnowingYourselfScreen extends ConsumerWidget {
  const KnowingYourselfScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(knowingYourselfProvider).value;

    return Scaffold(
      appBar: wrappingTitleAppBar(
        context,
        title: knowingYourselfSupplement.name,
        actions: [
          const SupplementInfoButton(knowingYourselfSupplement),
          EditIconButton(
            tooltip: knowingYourselfEditTitle,
            onPressed: () => context.push(knowingYourselfSupplement.editRoute),
          ),
        ],
      ),
      body: entries == null
          ? const SizedBox.shrink()
          : entries.isEmpty
          ? const _EmptyKnowingYourself()
          : _Sections(entries: entries),
    );
  }
}

class _Sections extends StatelessWidget {
  const _Sections({required this.entries});

  final KnowingYourselfEntries entries;

  @override
  Widget build(BuildContext context) {
    const categories = KnowingYourselfCategory.values;
    return ListView(
      padding: const EdgeInsets.all(Spacing.lg),
      children: [
        for (var i = 0; i < categories.length; i++) ...[
          if (i > 0) const SizedBox(height: Spacing.xl),
          _CategorySection(
            heading: categories[i].heading,
            items: entries.forCategory(categories[i]),
          ),
        ],
      ],
    );
  }
}

class _CategorySection extends StatelessWidget {
  const _CategorySection({required this.heading, required this.items});

  final String heading;
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(heading, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        if (items.isEmpty)
          Text(
            'None written yet',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          )
        else
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.sm),
            Card.outlined(
              margin: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(Spacing.lg),
                child: Text(items[i], style: theme.textTheme.bodyLarge),
              ),
            ),
          ],
      ],
    );
  }
}

class _EmptyKnowingYourself extends StatelessWidget {
  const _EmptyKnowingYourself();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You have not written any yet. Write down what you know about '
              'yourself — good, neutral, and bad.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: () => context.push(knowingYourselfSupplement.editRoute),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 48),
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
              ),
              child: const Text('Start writing'),
            ),
          ],
        ),
      ),
    );
  }
}

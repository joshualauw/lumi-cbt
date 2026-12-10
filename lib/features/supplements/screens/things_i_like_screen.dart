import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/edit_action.dart';
import '../../../theme/spacing.dart';
import '../logic/things_i_like.dart';
import '../providers/supplement_providers.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/supplement_info_button.dart';
import '../widgets/wrapping_title_app_bar.dart';

/// Things I like about me, read only: the lines in the order they were
/// written, each as a card with its number and its text in full. Nothing is
/// shown for a line not written yet, and nothing while the lines load, so the
/// invitation never flashes.
class ThingsILikeScreen extends ConsumerWidget {
  const ThingsILikeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(thingsILikeProvider).value;

    return Scaffold(
      appBar: wrappingTitleAppBar(
        context,
        title: thingsILikeSupplement.name,
        actions: [
          const SupplementInfoButton(thingsILikeSupplement),
          EditIconButton(
            tooltip: thingsILikeEditTitle,
            onPressed: () => context.push(thingsILikeSupplement.editRoute),
          ),
        ],
      ),
      body: items == null
          ? const SizedBox.shrink()
          : items.isEmpty
          ? const _EmptyThings()
          : _Lines(items: items),
    );
  }
}

class _Lines extends StatelessWidget {
  const _Lines({required this.items});

  final List<SupplementItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // One card per saved line, even beyond ten (restored from a backup);
    // nothing is shown for the lines not yet written.
    return ListView(
      padding: const EdgeInsets.all(Spacing.lg),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: Spacing.sm),
          child: Text(
            '${items.length} of $thingsILikeMax',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(height: Spacing.md),
          _LineCard(number: i + 1, text: items[i].title),
        ],
      ],
    );
  }
}

/// One written line: its number in a tonal circle and its text beside it, in
/// full. It is read only, so it needs no 48 touch target.
class _LineCard extends StatelessWidget {
  const _LineCard({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: '$number, $text',
      child: Card.outlined(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: Text('$number', style: theme.textTheme.labelLarge),
              ),
              const SizedBox(width: Spacing.md),
              Expanded(
                // Level with the circle's centre: (36 - 24) / 2.
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(text, style: theme.textTheme.bodyLarge),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyThings extends StatelessWidget {
  const _EmptyThings();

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
              'You have not written any yet. Write the first thing you like '
              'about yourself.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            // On its own line, centered, below the message.
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: () => context.push(thingsILikeSupplement.editRoute),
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

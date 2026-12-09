import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/edit_action.dart';
import '../../../theme/spacing.dart';
import '../logic/things_i_like.dart';
import '../providers/supplement_providers.dart';
import '../widgets/supplement_catalog.dart';

/// Things I like about myself, read only: the lines in the order they were
/// written, numbered 1 to 10, each in full. A row not written yet shows only
/// its number. Nothing is shown while the lines load, so the invitation never
/// flashes.
class ThingsILikeScreen extends ConsumerWidget {
  const ThingsILikeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(thingsILikeProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Things I like'),
        actions: [
          EditIconButton(
            tooltip: 'Edit things I like',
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
    // Every stored line shows, even beyond ten (restored from a backup).
    final rows = max(thingsILikeMax, items.length);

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
        for (var i = 0; i < rows; i++)
          _LineRow(
            number: i + 1,
            text: i < items.length ? items[i].title : null,
          ),
      ],
    );
  }
}

/// One numbered row. The number column is narrow and the rows are tight on
/// purpose: they are read only, so they need no 48 touch target.
class _LineRow extends StatelessWidget {
  const _LineRow({required this.number, required this.text});

  final int number;
  final String? text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: text == null ? '$number, not written' : '$number, $text',
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 40),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                child: Text(
                  '$number',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: Spacing.xs),
              Expanded(
                child: Text(text ?? '', style: theme.textTheme.bodyLarge),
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

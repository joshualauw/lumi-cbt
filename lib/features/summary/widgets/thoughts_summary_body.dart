import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/summary_period.dart';
import '../providers/summary_providers.dart';
import 'summary_empty_state.dart';
import 'thought_breakdown_cards.dart';
import 'thought_chooser.dart';
import 'thought_heatmap_card.dart';

/// Thoughts summary body below the shared Month chooser: thought chooser,
/// Belief/Exposure heatmap, breakdown cards, and calm empty states.
class ThoughtsSummaryBody extends ConsumerWidget {
  const ThoughtsSummaryBody({super.key, required this.month});

  final SummaryMonth month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final orderedAsync = ref.watch(summaryOrderedThoughtsProvider);
    final chosenAsync = ref.watch(chosenSummaryThoughtProvider);

    if (orderedAsync.hasError) {
      return Center(child: Text('${orderedAsync.error}'));
    }
    if (chosenAsync.hasError) {
      return Center(child: Text('${chosenAsync.error}'));
    }
    if (!orderedAsync.hasValue || !chosenAsync.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    final ordered = orderedAsync.requireValue;
    final chosen = chosenAsync.requireValue;
    if (ordered.isEmpty || chosen == null) {
      return const SummaryEmptyState(
        title: 'No thoughts yet',
        message: 'A thought you capture in Thoughts will be summarised here.',
      );
    }

    final summaryAsync = ref.watch(
      thoughtMonthSummaryProvider((thoughtId: chosen.id, month: month)),
    );
    final selectedMetric = ref.watch(selectedThoughtHeatmapMetricProvider);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (summaryAsync.hasError) {
      return Center(child: Text('${summaryAsync.error}'));
    }
    if (!summaryAsync.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    final summary = summaryAsync.requireValue;
    final chooser = ThoughtChooser(
      selected: chosen,
      thoughts: ordered,
      onSelected: (id) =>
          ref.read(selectedSummaryThoughtIdProvider.notifier).select(id),
    );

    if (!summary.hasAnyData) {
      final latest = summary.latestActivity;
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          Spacing.xs,
          Spacing.lg,
          Spacing.xl,
        ),
        children: [
          chooser,
          const SizedBox(height: Spacing.lg),
          SummaryEmptyState(
            title: 'Nothing for this thought in ${month.label}',
            message: 'No belief ratings and no exposures this month.',
            actionLabel: latest != null ? 'Go to ${latest.label}' : null,
            onAction: latest != null
                ? () => ref.read(selectedSummaryMonthProvider.notifier).goTo(
                    latest,
                  )
                : null,
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.xs,
        Spacing.lg,
        Spacing.xl,
      ),
      children: [
        chooser,
        const SizedBox(height: Spacing.md),
        ThoughtHeatmapCard(
          summary: summary,
          selectedMetric: selectedMetric,
          onSelectMetric: (m) =>
              ref.read(selectedThoughtHeatmapMetricProvider.notifier).select(m),
        ),
        const SizedBox(height: Spacing.lg),
        Text(
          'Monthly averages & counts',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        ThoughtBeliefBreakdownCard(summary: summary),
        const SizedBox(height: Spacing.md),
        ThoughtExposureBreakdownCard(summary: summary),
      ],
    );
  }
}

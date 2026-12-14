import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/info_action.dart';
import '../../../shared/intro_sheet.dart';
import '../../../theme/spacing.dart';
import '../../../theme/summary_colors.dart';
import '../../diary/logic/daily_basics.dart';
import '../../diary/logic/mood.dart';
import '../logic/mood_summary.dart';
import '../providers/summary_providers.dart';
import '../widgets/metric_breakdown_card.dart';
import '../widgets/mood_trend_card.dart';

/// Top-level Summary area hosting visual summaries of Lumi records, starting
/// with Mood combined with Daily basics.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  String _formatAverage(double? average, int maxScale) {
    if (average == null) return 'Avg —';
    return 'Avg ${average.toStringAsFixed(2)} / $maxScale';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = ref.watch(summaryTodayProvider)();
    final month = ref.watch(selectedSummaryMonthProvider);
    final week = ref.watch(selectedSummaryWeekProvider);
    final allowedWeeks = month.weeks(
      maxDay: month.isCurrentMonth(today) ? today : null,
    );
    final weekIndex = allowedWeeks.indexOf(week);
    final canGoNextMonth = !month.isCurrentMonth(today);
    final canGoPrevWeek = weekIndex > 0;
    final canGoNextWeek = weekIndex >= 0 && weekIndex < allowedWeeks.length - 1;

    final monthStatsAsync = ref.watch(monthMoodStatsProvider(month));
    final weekTrendAsync = ref.watch(weekMoodTrendProvider(week));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Summary'),
        actions: [
          InfoIconButton(
            tooltip: 'About Summary',
            onPressed: () => showIntroSheet(
              context,
              icon: Icons.insights,
              name: 'Summary',
              about:
                  'A calm visual overview of your Lumi records, built to spot '
                  'patterns and share progress in therapy.',
              sectionTitle: "What's here",
              lines: const [
                'Mood — a weekly 0–5 trend chart aligning your mood with '
                    'sleep, movement, and eating, plus monthly counts and '
                    'averages for each.',
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.xs,
              Spacing.lg,
              Spacing.xs,
            ),
            child: Row(
              children: [
                ChoiceChip(
                  label: const Text('Mood'),
                  selected: true,
                  showCheckmark: false,
                  onSelected: (_) {},
                  avatar: Icon(
                    Icons.mood,
                    size: 18,
                    color: colors.onSecondaryContainer,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Previous month',
                  onPressed: () => ref
                      .read(selectedSummaryMonthProvider.notifier)
                      .previousMonth(),
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    month.label,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: 'Next month',
                  onPressed: canGoNextMonth
                      ? () => ref
                            .read(selectedSummaryMonthProvider.notifier)
                            .nextMonth()
                      : null,
                  style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(
            child: _SummaryBody(
              monthStatsAsync: monthStatsAsync,
              weekTrendAsync: weekTrendAsync,
              canGoPrevWeek: canGoPrevWeek,
              canGoNextWeek: canGoNextWeek,
              onPreviousWeek: () => ref
                  .read(selectedSummaryWeekProvider.notifier)
                  .previousWeek(),
              onNextWeek: () =>
                  ref.read(selectedSummaryWeekProvider.notifier).nextWeek(),
              formatAverage: _formatAverage,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryBody extends StatelessWidget {
  const _SummaryBody({
    required this.monthStatsAsync,
    required this.weekTrendAsync,
    required this.canGoPrevWeek,
    required this.canGoNextWeek,
    required this.onPreviousWeek,
    required this.onNextWeek,
    required this.formatAverage,
  });

  final AsyncValue<MoodMonthStats> monthStatsAsync;
  final AsyncValue<MoodWeekTrend> weekTrendAsync;
  final bool canGoPrevWeek;
  final bool canGoNextWeek;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;
  final String Function(double? average, int maxScale) formatAverage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (monthStatsAsync.hasError) {
      return Center(child: Text('${monthStatsAsync.error}'));
    }
    if (weekTrendAsync.hasError) {
      return Center(child: Text('${weekTrendAsync.error}'));
    }
    if (!monthStatsAsync.hasValue || !weekTrendAsync.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    final stats = monthStatsAsync.requireValue;
    final trend = weekTrendAsync.requireValue;

    if (!stats.hasAnyData) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(Spacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.surfaceContainerHighest,
                foregroundColor: colors.onSurfaceVariant,
                child: const Icon(Icons.insights_outlined, size: 28),
              ),
              const SizedBox(height: Spacing.md),
              Text('No entries this month', style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.xs),
              Text(
                'Log a mood or daily basics in Diary to see your monthly summary.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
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
        MoodTrendCard(
          trend: trend,
          canGoPrevWeek: canGoPrevWeek,
          canGoNextWeek: canGoNextWeek,
          onPreviousWeek: onPreviousWeek,
          onNextWeek: onNextWeek,
        ),
        const SizedBox(height: Spacing.lg),
        Text(
          'Monthly averages & counts',
          style: theme.textTheme.labelLarge?.copyWith(
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        MetricBreakdownCard(
          title: 'Mood',
          color: summaryMoodColor,
          averageLabel: formatAverage(stats.moodAverage, 5),
          rows: [
            for (final mood in Mood.values.reversed)
              MetricBarRowData(
                label: '${mood.emoji} ${mood.label}',
                count: stats.moodCounts[mood] ?? 0,
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        MetricBreakdownCard(
          title: 'Sleep',
          color: summarySleepColor,
          averageLabel: formatAverage(stats.sleepAverage, 3),
          rows: [
            for (final bucket in SleepBucket.values.reversed)
              MetricBarRowData(
                label: bucket.label,
                subtitle: bucket.rangeHint,
                count: stats.sleepCounts[bucket] ?? 0,
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        MetricBreakdownCard(
          title: 'Movement',
          color: summaryMovementColor,
          averageLabel: formatAverage(stats.movementAverage, 3),
          rows: [
            for (final level in MovementLevel.values.reversed)
              MetricBarRowData(
                label: level.label,
                count: stats.movementCounts[level] ?? 0,
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        MetricBreakdownCard(
          title: 'Eating',
          color: summaryEatingColor,
          averageLabel: formatAverage(stats.eatingAverage, 3),
          rows: [
            for (final quality in EatingQuality.values.reversed)
              MetricBarRowData(
                label: quality.label,
                count: stats.eatingCounts[quality] ?? 0,
              ),
          ],
        ),
      ],
    );
  }
}

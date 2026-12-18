import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/info_action.dart';
import '../../../shared/intro_sheet.dart';
import '../../../theme/spacing.dart';
import '../../../theme/summary_colors.dart';
import '../../diary/logic/daily_basics.dart';
import '../../diary/logic/mood.dart';
import '../logic/mood_summary.dart';
import '../logic/summary_period.dart';
import '../providers/summary_providers.dart';
import '../widgets/metric_breakdown_card.dart';
import '../widgets/mood_trend_card.dart';
import '../widgets/summary_empty_state.dart';
import '../widgets/thoughts_summary_body.dart';

/// Top-level Summary area hosting visual summaries of Lumi records for Mood
/// and Thoughts.
class SummaryScreen extends ConsumerWidget {
  const SummaryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final today = ref.watch(summaryTodayProvider)();
    final type = ref.watch(selectedSummaryTypeProvider);
    final month = ref.watch(selectedSummaryMonthProvider);
    final canGoNextMonth = !month.isCurrentMonth(today);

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
                'Mood — a monthly trend chart for mood, sleep, movement, and '
                    'eating, plus monthly counts and averages for each.',
                'Thoughts — pick a thought to see a month calendar of its '
                    'belief ratings and exposure scores, with counts and '
                    'averages.',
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
            child: Align(
              alignment: Alignment.centerLeft,
              child: Wrap(
                spacing: Spacing.sm,
                runSpacing: Spacing.xs,
                children: [
                  ChoiceChip(
                    label: const Text('Mood'),
                    selected: type == SummaryType.mood,
                    showCheckmark: false,
                    onSelected: (_) => ref
                        .read(selectedSummaryTypeProvider.notifier)
                        .select(SummaryType.mood),
                    avatar: Icon(
                      Icons.mood,
                      size: 18,
                      color: type == SummaryType.mood
                          ? colors.onSecondaryContainer
                          : colors.onSurfaceVariant,
                    ),
                  ),
                  ChoiceChip(
                    label: const Text('Thoughts'),
                    selected: type == SummaryType.thoughts,
                    showCheckmark: false,
                    onSelected: (_) => ref
                        .read(selectedSummaryTypeProvider.notifier)
                        .select(SummaryType.thoughts),
                    avatar: Icon(
                      Icons.psychology,
                      size: 18,
                      color: type == SummaryType.thoughts
                          ? colors.onSecondaryContainer
                          : colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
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
            child: switch (type) {
              SummaryType.mood => _MoodSummaryBody(month: month),
              SummaryType.thoughts => ThoughtsSummaryBody(month: month),
            },
          ),
        ],
      ),
    );
  }
}

class _MoodSummaryBody extends ConsumerWidget {
  const _MoodSummaryBody({required this.month});

  final SummaryMonth month;

  String _formatAverage(double? average, int maxScale) {
    if (average == null) return 'Avg —';
    return 'Avg ${average.toStringAsFixed(2)} / $maxScale';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(monthMoodSummaryProvider(month));
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    if (summaryAsync.hasError) {
      return Center(child: Text('${summaryAsync.error}'));
    }
    if (!summaryAsync.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    final summary = summaryAsync.requireValue;

    if (!summary.hasAnyData) {
      return const SummaryEmptyState(
        title: 'No entries this month',
        message:
            'Log a mood or daily basics in Diary to see your monthly summary.',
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
        MoodTrendCard(summary: summary),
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
          averageLabel: _formatAverage(summary.moodAverage, 5),
          rows: [
            for (final mood in Mood.values.reversed)
              MetricBarRowData(
                label: '${mood.emoji} ${mood.label}',
                count: summary.moodCounts[mood] ?? 0,
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        MetricBreakdownCard(
          title: 'Sleep',
          color: summarySleepColor,
          averageLabel: _formatAverage(summary.sleepAverage, 3),
          rows: [
            for (final bucket in SleepBucket.values.reversed)
              MetricBarRowData(
                label: bucket.label,
                subtitle: bucket.rangeHint,
                count: summary.sleepCounts[bucket] ?? 0,
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        MetricBreakdownCard(
          title: 'Movement',
          color: summaryMovementColor,
          averageLabel: _formatAverage(summary.movementAverage, 3),
          rows: [
            for (final level in MovementLevel.values.reversed)
              MetricBarRowData(
                label: level.label,
                count: summary.movementCounts[level] ?? 0,
              ),
          ],
        ),
        const SizedBox(height: Spacing.md),
        MetricBreakdownCard(
          title: 'Eating',
          color: summaryEatingColor,
          averageLabel: _formatAverage(summary.eatingAverage, 3),
          rows: [
            for (final quality in EatingQuality.values.reversed)
              MetricBarRowData(
                label: quality.label,
                count: summary.eatingCounts[quality] ?? 0,
              ),
          ],
        ),
      ],
    );
  }
}

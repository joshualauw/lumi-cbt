import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../theme/spacing.dart';
import '../logic/positive_goals.dart';
import '../logic/supplement_keys.dart';
import '../providers/supplement_providers.dart';
import '../widgets/positive_goal_card.dart';
import '../widgets/positive_goal_dialog.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/supplement_info_button.dart';

/// Monthly and yearly positive goal checklists with period stepping and 1-tap
/// completion toggling in view mode.
class PositiveGoalsScreen extends ConsumerStatefulWidget {
  const PositiveGoalsScreen({super.key});

  @override
  ConsumerState<PositiveGoalsScreen> createState() =>
      _PositiveGoalsScreenState();
}

class _PositiveGoalsScreenState extends ConsumerState<PositiveGoalsScreen> {
  GoalScope _scope = GoalScope.monthly;
  late int _year;
  late int _month;

  @override
  void initState() {
    super.initState();
    final now = ref.read(positiveGoalsClockProvider)();
    _year = now.year;
    _month = now.month;
  }

  String get _periodKey => _scope == GoalScope.monthly
      ? monthPeriodKey(_year, _month)
      : yearPeriodKey(_year);

  String get _periodLabel => _scope == GoalScope.monthly
      ? formatMonthPeriod(_year, _month)
      : '$_year';

  void _stepPeriod(int delta) {
    setState(() {
      if (_scope == GoalScope.monthly) {
        final next = stepMonth(_year, _month, delta);
        _year = next.year;
        _month = next.month;
      } else {
        _year += delta;
      }
    });
  }

  Future<void> _addGoal() async {
    final title = await showPositiveGoalDialog(context, heading: 'Add goal');
    if (title == null) return;
    final details = PositiveGoalDetails(
      scope: _scope,
      period: _periodKey,
      done: false,
    );
    await ref
        .read(supplementItemsDaoProvider)
        .addItem(
          supplement: SupplementKeys.positiveGoals,
          title: title,
          details: details.toJsonString(),
        );
  }

  Future<void> _toggleGoal(PositiveGoalEntry entry, bool done) async {
    final updated = entry.details.copyWith(done: done);
    await ref
        .read(supplementItemsDaoProvider)
        .updateItem(
          entry.id,
          title: entry.title,
          details: updated.toJsonString(),
        );
  }

  Future<void> _editGoal(PositiveGoalEntry entry) async {
    final title = await showPositiveGoalDialog(
      context,
      heading: 'Edit goal',
      initial: entry.title,
    );
    if (title == null) return;
    await ref
        .read(supplementItemsDaoProvider)
        .updateItem(
          entry.id,
          title: title,
          details: entry.details.toJsonString(),
        );
  }

  Future<void> _deleteGoal(PositiveGoalEntry entry) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete goal?',
      message: '“${entry.title}” will be deleted. This cannot be undone.',
    );
    if (!confirmed) return;
    await ref.read(supplementItemsDaoProvider).deleteItem(entry.id);
  }

  @override
  Widget build(BuildContext context) {
    final allGoals = ref.watch(positiveGoalsProvider).value;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isMonthly = _scope == GoalScope.monthly;
    final goals = allGoals == null
        ? null
        : goalsForPeriod(allGoals, scope: _scope, period: _periodKey);
    final doneCount = goals == null ? 0 : goals.where((g) => g.done).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Positive goals'),
        actions: const [SupplementInfoButton(positiveGoalsSupplement)],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add goal',
        onPressed: _addGoal,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.md,
              Spacing.lg,
              Spacing.sm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<GoalScope>(
                segments: const [
                  ButtonSegment(
                    value: GoalScope.monthly,
                    label: Text('Monthly'),
                  ),
                  ButtonSegment(value: GoalScope.yearly, label: Text('Yearly')),
                ],
                selected: {_scope},
                onSelectionChanged: (selection) {
                  setState(() => _scope = selection.first);
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
            child: Row(
              children: [
                IconButton(
                  tooltip: isMonthly ? 'Previous month' : 'Previous year',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _stepPeriod(-1),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    _periodLabel,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: isMonthly ? 'Next month' : 'Next year',
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _stepPeriod(1),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Expanded(
            child: goals == null
                ? const SizedBox.shrink()
                : goals.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(Spacing.xl),
                      child: Text(
                        'No goals for $_periodLabel yet. Tap + to add one.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      Spacing.lg,
                      Spacing.sm,
                      Spacing.lg,
                      // Clears the floating button.
                      Spacing.lg + 56 + Spacing.lg,
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(bottom: Spacing.md),
                        child: Text(
                          '$doneCount of ${goals.length} done',
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      for (var i = 0; i < goals.length; i++) ...[
                        PositiveGoalCard(
                          entry: goals[i],
                          onToggle: (done) => _toggleGoal(goals[i], done),
                          onEdit: () => _editGoal(goals[i]),
                          onDelete: () => _deleteGoal(goals[i]),
                        ),
                        if (i + 1 < goals.length)
                          const SizedBox(height: Spacing.md),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/supplements/logic/positive_goals.dart';

SupplementItem _item(int id, String title, PositiveGoalDetails details) =>
    SupplementItem(
      id: id,
      supplement: 'positive_goals',
      title: title,
      details: details.toJsonString(),
      createdAt: id * 1000,
      updatedAt: id * 1000,
    );

void main() {
  // PG-003, PG-005
  group('period formatting and stepping', () {
    test('monthPeriodKey and yearPeriodKey pad digits', () {
      expect(monthPeriodKey(2026, 1), '2026-01');
      expect(monthPeriodKey(2026, 12), '2026-12');
      expect(yearPeriodKey(2026), '2026');
    });

    test('formatMonthPeriod prints month name and year', () {
      expect(formatMonthPeriod(2026, 12), 'December 2026');
      expect(formatMonthPeriod(2027, 1), 'January 2027');
    });

    test('stepMonth wraps cleanly across year boundaries', () {
      expect(stepMonth(2026, 12, 1), (year: 2027, month: 1));
      expect(stepMonth(2026, 1, -1), (year: 2025, month: 12));
      expect(stepMonth(2026, 6, -1), (year: 2026, month: 5));
    });
  });

  // PG-006
  group('PositiveGoalDetails JSON and filtering', () {
    test('round-trips scope, period, and done state', () {
      const details = PositiveGoalDetails(
        scope: GoalScope.yearly,
        period: '2026',
        done: true,
      );
      final parsed = PositiveGoalDetails.fromJson(details.toJsonString());
      expect(parsed.scope, GoalScope.yearly);
      expect(parsed.period, '2026');
      expect(parsed.done, isTrue);
    });

    test('falls back safely on malformed JSON', () {
      final parsed = PositiveGoalDetails.fromJson('not-json');
      expect(parsed.scope, GoalScope.monthly);
      expect(parsed.period, '');
      expect(parsed.done, isFalse);
    });

    test('goalsForPeriod isolates scope and period while keeping order', () {
      final entries = [
        PositiveGoalEntry.fromItem(
          _item(
            1,
            'Dec A',
            const PositiveGoalDetails(
              scope: GoalScope.monthly,
              period: '2026-12',
            ),
          ),
        ),
        PositiveGoalEntry.fromItem(
          _item(
            2,
            'Year 2026',
            const PositiveGoalDetails(scope: GoalScope.yearly, period: '2026'),
          ),
        ),
        PositiveGoalEntry.fromItem(
          _item(
            3,
            'Dec B',
            const PositiveGoalDetails(
              scope: GoalScope.monthly,
              period: '2026-12',
              done: true,
            ),
          ),
        ),
      ];

      final dec = goalsForPeriod(
        entries,
        scope: GoalScope.monthly,
        period: '2026-12',
      );
      expect(dec.map((e) => e.title), ['Dec A', 'Dec B']);

      final jan = goalsForPeriod(
        entries,
        scope: GoalScope.monthly,
        period: '2027-01',
      );
      expect(jan, isEmpty);

      final yearly = goalsForPeriod(
        entries,
        scope: GoalScope.yearly,
        period: '2026',
      );
      expect(yearly.map((e) => e.title), ['Year 2026']);
    });
  });

  // PG-019, PG-022
  group('positiveGoalTitleError', () {
    test('rejects empty and whitespace-only titles', () {
      expect(positiveGoalTitleError(''), 'Enter a goal');
      expect(positiveGoalTitleError('   \n\t  '), 'Enter a goal');
    });

    test('accepts non-empty trimmed titles', () {
      expect(positiveGoalTitleError('  Walk daily  '), isNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/settings/logic/pdf_report_model.dart';
import 'package:lumi_cbt/features/supplements/logic/people_around_me.dart';
import 'package:lumi_cbt/features/supplements/logic/positive_goals.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';

int _ms(int year, int month, int day, [int hour = 12]) =>
    DateTime(year, month, day, hour).millisecondsSinceEpoch;

void main() {
  group('buildPdfReportModel', () {
    test('handles empty database cleanly (PE-009, PE-023)', () {
      final model = buildPdfReportModel(
        const DatabaseSnapshot(
          thoughts: [],
          beliefRatings: [],
          exerciseRecords: [],
        ),
        exportedAt: DateTime(2026, 12, 14),
      );

      expect(model.range, isNull);
      expect(model.thoughts, isEmpty);
      expect(model.diaryDays, isEmpty);
      expect(model.thoughtsOverview.totalThoughts, 0);
      expect(model.thoughtsOverview.avgBeliefDelta, isNull);
      expect(model.thoughtsOverview.avgExposureScore, isNull);
      expect(model.diaryOverview.moodDaysCount, 0);
      expect(model.diaryOverview.avgSleepHours, isNull);
      expect(model.supplements.copingKit, isEmpty);
      expect(model.supplements.knowingYourself.isEmpty, isTrue);
      expect(model.supplements.positiveGoals, isEmpty);
    });

    test('All time computes Overview metrics and includes all items '
        '(PE-011, PE-013, PE-014, PE-018)', () {
      final snapshot = DatabaseSnapshot(
        thoughts: [
          Thought(
            id: 1,
            situation: 'Team presentation',
            anxiousThought: 'I will freeze up',
            priority: ThoughtPriority.high,
            createdAt: _ms(2026, 10, 20),
            updatedAt: _ms(2026, 12, 4),
          ),
          Thought(
            id: 2,
            situation: 'Delayed reply',
            anxiousThought: 'They are upset with me',
            priority: ThoughtPriority.medium,
            createdAt: _ms(2026, 11, 16),
            updatedAt: _ms(2026, 11, 16),
          ),
        ],
        beliefRatings: [
          BeliefRating(id: 1, thoughtId: 1, value: 8, createdAt: _ms(2026, 10, 20)),
          BeliefRating(id: 2, thoughtId: 1, value: 4, createdAt: _ms(2026, 12, 4)),
          BeliefRating(id: 3, thoughtId: 2, value: 6, createdAt: _ms(2026, 11, 16)),
        ],
        exerciseRecords: [
          ExerciseRecord(
            id: 1,
            thoughtId: 1,
            exercise: ExerciseKeys.detective,
            answers: const DetectiveAnswers(
              trueClues: ['Felt nervous before'],
              disproveClues: ['Team thanked me last time'],
              statement: 'Nervous does not mean failing.',
            ).toJson(),
            createdAt: _ms(2026, 10, 21),
            updatedAt: _ms(2026, 10, 21),
          ),
        ],
        exposures: [
          Exposure(
            id: 10,
            thoughtId: 1,
            day: '2026-12-04',
            score: 8,
            note: 'Went smoothly',
            createdAt: _ms(2026, 12, 4),
            updatedAt: _ms(2026, 12, 4),
          ),
        ],
        exposureComparisons: [
          ExposureComparison(
            id: 1,
            exposureId: 10,
            exercise: ExerciseKeys.detective,
            body: 'Realistic thought held up.',
            createdAt: _ms(2026, 12, 4),
            updatedAt: _ms(2026, 12, 4),
          ),
        ],
        diaryEntries: [
          DiaryEntry(
            id: 1,
            day: '2026-12-04',
            mood: Mood.good.value,
            body: 'Steady day',
            createdAt: _ms(2026, 12, 4),
            updatedAt: _ms(2026, 12, 4),
          ),
          DiaryEntry(
            id: 2,
            day: '2026-12-05',
            mood: Mood.great.value,
            body: '',
            createdAt: _ms(2026, 12, 5),
            updatedAt: _ms(2026, 12, 5),
          ),
        ],
        dailyBasics: [
          DailyBasicsLog(
            id: 1,
            day: '2026-12-04',
            sleepHours: 7.5,
            sleepNote: '',
            movement: 'active',
            movementNote: '',
            eating: 'good',
            eatingNote: '',
            createdAt: _ms(2026, 12, 4),
            updatedAt: _ms(2026, 12, 4),
          ),
          DailyBasicsLog(
            id: 2,
            day: '2026-12-05',
            sleepHours: 6.5,
            sleepNote: '',
            movement: 'light',
            movementNote: '',
            eating: 'okay',
            eatingNote: '',
            createdAt: _ms(2026, 12, 5),
            updatedAt: _ms(2026, 12, 5),
          ),
        ],
      );

      final model = buildPdfReportModel(
        snapshot,
        exportedAt: DateTime(2026, 12, 14),
      );

      final tOverview = model.thoughtsOverview;
      expect(tOverview.totalThoughts, 2);
      expect(tOverview.rescoredCount, 1);
      expect(tOverview.avgBeliefStart, 8.0);
      expect(tOverview.avgBeliefLatest, 4.0);
      expect(tOverview.avgBeliefDelta, -4.0);
      expect(tOverview.comfortableCount, 1);
      expect(tOverview.manageableCount, 1);
      expect(tOverview.unapproachableCount, 0);
      expect(tOverview.attemptedExercisesCount, 1);
      expect(tOverview.exposuresCount, 1);
      expect(tOverview.avgExposureScore, 8.0);

      // Only attempted Detective exercise appears on thought 1.
      final thought1 = model.thoughts.firstWhere((t) => t.id == 1);
      expect(thought1.exercises.map((e) => e.key), [ExerciseKeys.detective]);
      expect(thought1.exercises.first.done, 3);
      expect(thought1.exercises.first.total, 3);
      expect(thought1.exposures.single.comparisons.single.exerciseTitle, 'Detective');

      final dOverview = model.diaryOverview;
      expect(dOverview.moodDaysCount, 2);
      expect(dOverview.dailyBasicsDaysCount, 2);
      expect(dOverview.moodCounts[Mood.good], 1);
      expect(dOverview.moodCounts[Mood.great], 1);
      expect(dOverview.moodTrend.map((p) => p.day), ['2026-12-04', '2026-12-05']);
      expect(dOverview.avgSleepHours, 7.0);
      expect(dOverview.minSleepHours, 6.5);
      expect(dOverview.maxSleepHours, 7.5);
      expect(dOverview.activeMovementCount, 1);
      expect(dOverview.lightMovementCount, 1);
      expect(dOverview.goodEatingCount, 1);
      expect(dOverview.okayEatingCount, 1);
    });

    test('custom range keeps earlier thoughts, scopes rescores/exposures/diary, '
        'excludes future thoughts, and keeps all supplements including Positive goals '
        '(PE-012, PE-015, PE-016, PE-017, PE-020, PE-021, PE-022)', () {
      final range = PdfDateRange(
        start: DateTime(2026, 11, 1),
        end: DateTime(2026, 11, 30),
      );

      final snapshot = DatabaseSnapshot(
        thoughts: [
          // Created before range: must still appear with baseline + Nov changes.
          Thought(
            id: 1,
            situation: 'Earlier thought',
            anxiousThought: 'Old fear',
            priority: ThoughtPriority.high,
            createdAt: _ms(2026, 10, 10),
            updatedAt: _ms(2026, 11, 20),
          ),
          // Created after range end: must be excluded.
          Thought(
            id: 2,
            situation: 'Future thought',
            anxiousThought: 'December fear',
            priority: ThoughtPriority.low,
            createdAt: _ms(2026, 12, 5),
            updatedAt: _ms(2026, 12, 5),
          ),
        ],
        beliefRatings: [
          BeliefRating(id: 1, thoughtId: 1, value: 9, createdAt: _ms(2026, 10, 10)),
          BeliefRating(id: 2, thoughtId: 1, value: 7, createdAt: _ms(2026, 10, 28)),
          BeliefRating(id: 3, thoughtId: 1, value: 5, createdAt: _ms(2026, 11, 15)),
          BeliefRating(id: 4, thoughtId: 1, value: 2, createdAt: _ms(2026, 12, 10)),
        ],
        exerciseRecords: const [],
        exposures: [
          // Before range: excluded.
          Exposure(
            id: 1,
            thoughtId: 1,
            day: '2026-10-25',
            score: 3,
            note: 'Too early',
            createdAt: _ms(2026, 10, 25),
            updatedAt: _ms(2026, 10, 25),
          ),
          // Inside range: included (also creates a Diary day with no DiaryEntry).
          Exposure(
            id: 2,
            thoughtId: 1,
            day: '2026-11-18',
            score: 7,
            note: 'In range',
            createdAt: _ms(2026, 11, 18),
            updatedAt: _ms(2026, 11, 18),
          ),
        ],
        diaryEntries: [
          DiaryEntry(
            id: 1,
            day: '2026-10-20',
            mood: Mood.bad.value,
            body: 'Out of range',
            createdAt: _ms(2026, 10, 20),
            updatedAt: _ms(2026, 10, 20),
          ),
          DiaryEntry(
            id: 2,
            day: '2026-11-10',
            mood: Mood.okay.value,
            body: 'In range',
            createdAt: _ms(2026, 11, 10),
            updatedAt: _ms(2026, 11, 10),
          ),
        ],
        dailyBasics: [
          // Basics-only day inside range.
          DailyBasicsLog(
            id: 1,
            day: '2026-11-12',
            sleepHours: 8.0,
            sleepNote: '',
            movement: 'none',
            movementNote: '',
            eating: 'good',
            eatingNote: '',
            createdAt: _ms(2026, 11, 12),
            updatedAt: _ms(2026, 11, 12),
          ),
        ],
        supplementItems: [
          SupplementItem(
            id: 1,
            supplement: SupplementKeys.copingKit,
            title: 'Box breathing',
            details: '4-4-4-4',
            createdAt: _ms(2026, 10, 1),
            updatedAt: _ms(2026, 10, 1),
          ),
          SupplementItem(
            id: 2,
            supplement: SupplementKeys.peopleAroundMe,
            title: 'Alex',
            details: const PersonDetails(
              group: PersonGroup.friends,
              comfort: 4,
              notes: 'Supportive',
            ).toJsonString(),
            createdAt: _ms(2026, 10, 1),
            updatedAt: _ms(2026, 10, 1),
          ),
          // Goals from different periods, ordered by createdAt regardless of goal period.
          SupplementItem(
            id: 3,
            supplement: SupplementKeys.positiveGoals,
            title: 'Goal created second (2025 period)',
            details: const PositiveGoalDetails(
              scope: GoalScope.yearly,
              period: '2025',
              done: true,
            ).toJsonString(),
            createdAt: _ms(2026, 12, 10),
            updatedAt: _ms(2026, 12, 10),
          ),
          SupplementItem(
            id: 4,
            supplement: SupplementKeys.positiveGoals,
            title: 'Goal created first (2027 period)',
            details: const PositiveGoalDetails(
              scope: GoalScope.monthly,
              period: '2027-03',
              done: false,
            ).toJsonString(),
            createdAt: _ms(2026, 10, 5),
            updatedAt: _ms(2026, 10, 5),
          ),
        ],
      );

      final model = buildPdfReportModel(
        snapshot,
        range: range,
        exportedAt: DateTime(2026, 12, 14),
      );

      expect(model.range, isNotNull);
      expect(model.thoughts.map((t) => t.id), [1]);

      final t1 = model.thoughts.single;
      // Entering baseline is 7 (28 Oct), followed by 5 (15 Nov); 10 Dec rating excluded.
      expect(t1.beliefHistory.map((p) => p.value), [7, 5]);
      expect(t1.rescoredInRange, isTrue);
      expect(t1.exposures.map((e) => e.day), ['2026-11-18']);

      // Diary days include entry day, basics-only day, and exposure-only day; Oct 20 excluded.
      expect(
        model.diaryDays.map((d) => d.day),
        ['2026-11-18', '2026-11-12', '2026-11-10'],
      );
      expect(model.diaryOverview.moodDaysCount, 1);

      // Supplements all included; Positive goals ordered by createdAt.
      expect(model.supplements.copingKit.single.title, 'Box breathing');
      expect(model.supplements.peopleAroundMe[PersonGroup.friends]!.single.name, 'Alex');
      expect(
        model.supplements.positiveGoals.map((g) => g.title),
        [
          'Goal created first (2027 period)',
          'Goal created second (2025 period)',
        ],
      );
    });
  });
}

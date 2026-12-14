import '../../../db/app_database.dart';
import '../../../db/daos/backup_dao.dart';
import '../../../db/tables/thoughts.dart';
import '../../diary/logic/mood.dart';
import '../../exercises/logic/body_feelings_answers.dart';
import '../../exercises/logic/body_feelings_parts.dart';
import '../../exercises/logic/brace_yourself_answers.dart';
import '../../exercises/logic/brace_yourself_parts.dart';
import '../../exercises/logic/control_check_answers.dart';
import '../../exercises/logic/control_check_parts.dart';
import '../../exercises/logic/detective_answers.dart';
import '../../exercises/logic/detective_parts.dart';
import '../../exercises/logic/doneness.dart';
import '../../exercises/logic/exercise_keys.dart';
import '../../exercises/logic/predict_outcome_answers.dart';
import '../../exercises/logic/predict_outcome_parts.dart';
import '../../supplements/logic/assertiveness_regulator.dart';
import '../../supplements/logic/knowing_yourself.dart';
import '../../supplements/logic/people_around_me.dart';
import '../../supplements/logic/positive_goals.dart';
import '../../supplements/logic/supplement_keys.dart';

/// Inclusive local-date range for scoping a PDF report.
class PdfDateRange {
  PdfDateRange({required DateTime start, required DateTime end})
    : start = DateTime(start.year, start.month, start.day),
      end = DateTime(end.year, end.month, end.day) {
    if (this.start.isAfter(this.end)) {
      throw ArgumentError('Start date must be on or before end date');
    }
  }

  final DateTime start;
  final DateTime end;

  String get startKey => _dayKey(start);
  String get endKey => _dayKey(end);

  bool containsDayKey(String day) =>
      day.compareTo(startKey) >= 0 && day.compareTo(endKey) <= 0;
}

enum PdfBeliefBand {
  unapproachable('Unapproachable'),
  manageable('Manageable'),
  comfortable('Comfortable');

  const PdfBeliefBand(this.label);

  final String label;

  static PdfBeliefBand fromRating(int value) {
    if (value >= 8) return PdfBeliefBand.unapproachable;
    if (value >= 5) return PdfBeliefBand.manageable;
    return PdfBeliefBand.comfortable;
  }
}

class PdfBeliefPoint {
  const PdfBeliefPoint({
    required this.value,
    required this.date,
    required this.isBaseline,
  });

  final int value;
  final DateTime date;
  final bool isBaseline;
}

class PdfExerciseField {
  const PdfExerciseField({required this.label, required this.value});

  final String label;
  final String value;
}

class PdfExerciseSummary {
  const PdfExerciseSummary({
    required this.key,
    required this.title,
    required this.done,
    required this.total,
    required this.fields,
  });

  final String key;
  final String title;
  final int done;
  final int total;
  final List<PdfExerciseField> fields;
}

class PdfExposureComparisonItem {
  const PdfExposureComparisonItem({
    required this.exerciseTitle,
    required this.text,
  });

  final String exerciseTitle;
  final String text;
}

class PdfExposureItem {
  const PdfExposureItem({
    required this.day,
    required this.score,
    required this.note,
    required this.comparisons,
  });

  final String day;
  final int score;
  final String note;
  final List<PdfExposureComparisonItem> comparisons;
}

class PdfThoughtReport {
  const PdfThoughtReport({
    required this.id,
    required this.situation,
    required this.anxiousThought,
    required this.priority,
    required this.createdAt,
    required this.beliefHistory,
    required this.rescoredInRange,
    required this.latestBand,
    required this.exercises,
    required this.exposures,
  });

  final int id;
  final String situation;
  final String anxiousThought;
  final ThoughtPriority? priority;
  final DateTime createdAt;
  final List<PdfBeliefPoint> beliefHistory;
  final bool rescoredInRange;
  final PdfBeliefBand? latestBand;
  final List<PdfExerciseSummary> exercises;
  final List<PdfExposureItem> exposures;
}

class PdfThoughtsOverview {
  const PdfThoughtsOverview({
    required this.totalThoughts,
    required this.rescoredCount,
    required this.avgBeliefStart,
    required this.avgBeliefLatest,
    required this.unapproachableCount,
    required this.manageableCount,
    required this.comfortableCount,
    required this.attemptedExercisesCount,
    required this.exposuresCount,
    required this.avgExposureScore,
  });

  final int totalThoughts;
  final int rescoredCount;
  final double? avgBeliefStart;
  final double? avgBeliefLatest;
  final int unapproachableCount;
  final int manageableCount;
  final int comfortableCount;
  final int attemptedExercisesCount;
  final int exposuresCount;
  final double? avgExposureScore;

  double? get avgBeliefDelta =>
      avgBeliefStart != null && avgBeliefLatest != null
      ? avgBeliefLatest! - avgBeliefStart!
      : null;
}

class PdfMoodPoint {
  const PdfMoodPoint({required this.day, required this.mood});

  final String day;
  final Mood mood;
}

class PdfDiaryExposure {
  const PdfDiaryExposure({
    required this.thoughtSummary,
    required this.score,
    required this.note,
  });

  final String thoughtSummary;
  final int score;
  final String note;
}

class PdfDiaryDay {
  const PdfDiaryDay({
    required this.day,
    required this.mood,
    required this.body,
    required this.dailyBasics,
    required this.exposures,
  });

  final String day;
  final Mood? mood;
  final String body;
  final DailyBasicsLog? dailyBasics;
  final List<PdfDiaryExposure> exposures;
}

class PdfDiaryOverview {
  const PdfDiaryOverview({
    required this.moodDaysCount,
    required this.dailyBasicsDaysCount,
    required this.exposuresCount,
    required this.moodCounts,
    required this.moodTrend,
    required this.avgSleepHours,
    required this.minSleepHours,
    required this.maxSleepHours,
    required this.activeMovementCount,
    required this.lightMovementCount,
    required this.noneMovementCount,
    required this.goodEatingCount,
    required this.okayEatingCount,
    required this.badEatingCount,
  });

  final int moodDaysCount;
  final int dailyBasicsDaysCount;
  final int exposuresCount;
  final Map<Mood, int> moodCounts;
  final List<PdfMoodPoint> moodTrend;
  final double? avgSleepHours;
  final double? minSleepHours;
  final double? maxSleepHours;
  final int activeMovementCount;
  final int lightMovementCount;
  final int noneMovementCount;
  final int goodEatingCount;
  final int okayEatingCount;
  final int badEatingCount;
}

class PdfSupplementsReport {
  const PdfSupplementsReport({
    required this.copingKit,
    required this.knowingYourself,
    required this.peopleAroundMe,
    required this.assertiveness,
    required this.positiveGoals,
  });

  final List<SupplementItem> copingKit;
  final KnowingYourselfEntries knowingYourself;
  final Map<PersonGroup, List<PersonEntry>> peopleAroundMe;
  final AssertivenessEntries assertiveness;
  final List<PositiveGoalEntry> positiveGoals;
}

class PdfReportModel {
  const PdfReportModel({
    required this.exportedAt,
    required this.range,
    required this.thoughtsOverview,
    required this.diaryOverview,
    required this.thoughts,
    required this.diaryDays,
    required this.supplements,
  });

  final DateTime exportedAt;
  final PdfDateRange? range;
  final PdfThoughtsOverview thoughtsOverview;
  final PdfDiaryOverview diaryOverview;
  final List<PdfThoughtReport> thoughts;
  final List<PdfDiaryDay> diaryDays;
  final PdfSupplementsReport supplements;
}

/// Builds the complete report model from a consistent [DatabaseSnapshot].
PdfReportModel buildPdfReportModel(
  DatabaseSnapshot snapshot, {
  PdfDateRange? range,
  required DateTime exportedAt,
}) {
  final ratingsByThought = <int, List<BeliefRating>>{};
  for (final r in snapshot.beliefRatings) {
    (ratingsByThought[r.thoughtId] ??= []).add(r);
  }
  for (final list in ratingsByThought.values) {
    list.sort((a, b) {
      final cmp = a.createdAt.compareTo(b.createdAt);
      return cmp != 0 ? cmp : a.id.compareTo(b.id);
    });
  }

  final exercisesByThought = <int, Map<String, ExerciseRecord>>{};
  for (final rec in snapshot.exerciseRecords) {
    (exercisesByThought[rec.thoughtId] ??= {})[rec.exercise] = rec;
  }

  final comparisonsByExposure = <int, List<ExposureComparison>>{};
  for (final comp in snapshot.exposureComparisons) {
    (comparisonsByExposure[comp.exposureId] ??= []).add(comp);
  }

  final exposuresByThought = <int, List<Exposure>>{};
  final exposuresByDay = <String, List<Exposure>>{};
  for (final exp in snapshot.exposures) {
    if (range != null && !range.containsDayKey(exp.day)) continue;
    (exposuresByThought[exp.thoughtId] ??= []).add(exp);
    (exposuresByDay[exp.day] ??= []).add(exp);
  }

  final thoughtsById = <int, Thought>{
    for (final t in snapshot.thoughts) t.id: t,
  };

  final includedThoughts = <Thought>[
    for (final t in snapshot.thoughts)
      if (range == null ||
          _dayKey(_localDate(t.createdAt)).compareTo(range.endKey) <= 0)
        t,
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  final thoughtReports = <PdfThoughtReport>[];
  var rescoredCount = 0;
  var startSum = 0;
  var latestSum = 0;
  var unapproachable = 0;
  var manageable = 0;
  var comfortable = 0;
  var attemptedExercisesCount = 0;
  var thoughtExposuresCount = 0;
  var thoughtExposureScoreSum = 0;

  for (final thought in includedThoughts) {
    final allRatings = ratingsByThought[thought.id] ?? const <BeliefRating>[];
    final (:history, :rescored) = _scopeBeliefHistory(allRatings, range);
    final latestRating = history.isEmpty ? null : history.last.value;
    final band = latestRating == null
        ? null
        : PdfBeliefBand.fromRating(latestRating);

    if (band == PdfBeliefBand.unapproachable) unapproachable++;
    if (band == PdfBeliefBand.manageable) manageable++;
    if (band == PdfBeliefBand.comfortable) comfortable++;

    if (rescored && history.length >= 2) {
      rescoredCount++;
      startSum += history.first.value;
      latestSum += history.last.value;
    }

    final exercises = _decodeExercises(exercisesByThought[thought.id]);
    attemptedExercisesCount += exercises.length;

    final rawExposures = <Exposure>[
      ...(exposuresByThought[thought.id] ?? const <Exposure>[]),
    ]..sort((a, b) => a.day.compareTo(b.day));
    final exposures = <PdfExposureItem>[];
    for (final exp in rawExposures) {
      thoughtExposuresCount++;
      thoughtExposureScoreSum += exp.score;
      final comps =
          comparisonsByExposure[exp.id] ?? const <ExposureComparison>[];
      exposures.add(
        PdfExposureItem(
          day: exp.day,
          score: exp.score,
          note: exp.note,
          comparisons: [
            for (final c in comps)
              PdfExposureComparisonItem(
                exerciseTitle: _exerciseTitle(c.exercise),
                text: c.body,
              ),
          ],
        ),
      );
    }

    thoughtReports.add(
      PdfThoughtReport(
        id: thought.id,
        situation: thought.situation,
        anxiousThought: thought.anxiousThought,
        priority: thought.priority,
        createdAt: DateTime.fromMillisecondsSinceEpoch(thought.createdAt),
        beliefHistory: history,
        rescoredInRange: rescored,
        latestBand: band,
        exercises: exercises,
        exposures: exposures,
      ),
    );
  }

  final thoughtsOverview = PdfThoughtsOverview(
    totalThoughts: thoughtReports.length,
    rescoredCount: rescoredCount,
    avgBeliefStart: rescoredCount > 0 ? startSum / rescoredCount : null,
    avgBeliefLatest: rescoredCount > 0 ? latestSum / rescoredCount : null,
    unapproachableCount: unapproachable,
    manageableCount: manageable,
    comfortableCount: comfortable,
    attemptedExercisesCount: attemptedExercisesCount,
    exposuresCount: thoughtExposuresCount,
    avgExposureScore: thoughtExposuresCount > 0
        ? thoughtExposureScoreSum / thoughtExposuresCount
        : null,
  );

  // Diary & Daily basics scoped by range.
  final diaryByDay = <String, DiaryEntry>{};
  for (final e in snapshot.diaryEntries) {
    if (range != null && !range.containsDayKey(e.day)) continue;
    diaryByDay[e.day] = e;
  }

  final basicsByDay = <String, DailyBasicsLog>{};
  for (final b in snapshot.dailyBasics) {
    if (range != null && !range.containsDayKey(b.day)) continue;
    basicsByDay[b.day] = b;
  }

  final allDiaryDayKeys = <String>{
    ...diaryByDay.keys,
    ...basicsByDay.keys,
    ...exposuresByDay.keys,
  }.toList()..sort((a, b) => b.compareTo(a));

  final moodCounts = <Mood, int>{for (final m in Mood.values) m: 0};
  final moodTrend = <PdfMoodPoint>[];
  var moodDaysCount = 0;

  final sortedDiaryEntries = diaryByDay.values.toList()
    ..sort((a, b) => a.day.compareTo(b.day));
  for (final entry in sortedDiaryEntries) {
    final mood = Mood.fromValue(entry.mood);
    if (mood != null) {
      moodDaysCount++;
      moodCounts[mood] = (moodCounts[mood] ?? 0) + 1;
      moodTrend.add(PdfMoodPoint(day: entry.day, mood: mood));
    }
  }

  var sleepCount = 0;
  var sleepSum = 0.0;
  double? minSleep;
  double? maxSleep;
  var activeMove = 0;
  var lightMove = 0;
  var noneMove = 0;
  var goodEat = 0;
  var okayEat = 0;
  var badEat = 0;

  for (final b in basicsByDay.values) {
    final s = b.sleepHours;
    if (s != null) {
      sleepCount++;
      sleepSum += s;
      minSleep = minSleep == null || s < minSleep ? s : minSleep;
      maxSleep = maxSleep == null || s > maxSleep ? s : maxSleep;
    }
    switch (b.movement) {
      case 'active':
        activeMove++;
      case 'light':
        lightMove++;
      case 'none':
        noneMove++;
    }
    switch (b.eating) {
      case 'good':
        goodEat++;
      case 'okay':
        okayEat++;
      case 'bad':
        badEat++;
    }
  }

  final diaryDays = <PdfDiaryDay>[];
  var diaryExposuresCount = 0;
  for (final day in allDiaryDayKeys) {
    final entry = diaryByDay[day];
    final basics = basicsByDay[day];
    final dayExposures = exposuresByDay[day] ?? const <Exposure>[];
    diaryExposuresCount += dayExposures.length;
    diaryDays.add(
      PdfDiaryDay(
        day: day,
        mood: entry == null ? null : Mood.fromValue(entry.mood),
        body: entry?.body ?? '',
        dailyBasics: basics,
        exposures: [
          for (final exp in dayExposures)
            PdfDiaryExposure(
              thoughtSummary:
                  thoughtsById[exp.thoughtId]?.situation.isNotEmpty == true
                  ? thoughtsById[exp.thoughtId]!.situation
                  : (thoughtsById[exp.thoughtId]?.anxiousThought ?? 'Thought'),
              score: exp.score,
              note: exp.note,
            ),
        ],
      ),
    );
  }

  final diaryOverview = PdfDiaryOverview(
    moodDaysCount: moodDaysCount,
    dailyBasicsDaysCount: basicsByDay.length,
    exposuresCount: diaryExposuresCount,
    moodCounts: moodCounts,
    moodTrend: moodTrend,
    avgSleepHours: sleepCount > 0 ? sleepSum / sleepCount : null,
    minSleepHours: minSleep,
    maxSleepHours: maxSleep,
    activeMovementCount: activeMove,
    lightMovementCount: lightMove,
    noneMovementCount: noneMove,
    goodEatingCount: goodEat,
    okayEatingCount: okayEat,
    badEatingCount: badEat,
  );

  // Supplements: always all five in full; Positive goals ordered by createdAt.
  final copingItems = <SupplementItem>[];
  final knowingItems = <SupplementItem>[];
  final peopleItems = <SupplementItem>[];
  final assertItems = <SupplementItem>[];
  final goalItems = <SupplementItem>[];

  for (final item in snapshot.supplementItems) {
    switch (item.supplement) {
      case SupplementKeys.copingKit:
        copingItems.add(item);
      case SupplementKeys.knowingYourself:
        knowingItems.add(item);
      case SupplementKeys.peopleAroundMe:
        peopleItems.add(item);
      case SupplementKeys.assertivenessRegulator:
        assertItems.add(item);
      case SupplementKeys.positiveGoals:
        goalItems.add(item);
    }
  }

  final groupedPeople = <PersonGroup, List<PersonEntry>>{
    for (final g in PersonGroup.values) g: <PersonEntry>[],
  };
  for (final item in peopleItems) {
    final entry = PersonEntry.fromItem(item);
    groupedPeople[entry.group]!.add(entry);
  }

  goalItems.sort((a, b) {
    final cmp = a.createdAt.compareTo(b.createdAt);
    return cmp != 0 ? cmp : a.id.compareTo(b.id);
  });

  final supplements = PdfSupplementsReport(
    copingKit: copingItems,
    knowingYourself: groupKnowingYourselfItems(knowingItems),
    peopleAroundMe: groupedPeople,
    assertiveness: groupAssertivenessItems(assertItems),
    positiveGoals: [for (final i in goalItems) PositiveGoalEntry.fromItem(i)],
  );

  return PdfReportModel(
    exportedAt: exportedAt,
    range: range,
    thoughtsOverview: thoughtsOverview,
    diaryOverview: diaryOverview,
    thoughts: thoughtReports,
    diaryDays: diaryDays,
    supplements: supplements,
  );
}

({List<PdfBeliefPoint> history, bool rescored}) _scopeBeliefHistory(
  List<BeliefRating> sortedRatings,
  PdfDateRange? range,
) {
  if (sortedRatings.isEmpty) {
    return (history: const [], rescored: false);
  }

  if (range == null) {
    final points = [
      for (var i = 0; i < sortedRatings.length; i++)
        PdfBeliefPoint(
          value: sortedRatings[i].value,
          date: DateTime.fromMillisecondsSinceEpoch(sortedRatings[i].createdAt),
          isBaseline: i == 0,
        ),
    ];
    return (history: points, rescored: points.length >= 2);
  }

  BeliefRating? baseline;
  final inRange = <BeliefRating>[];
  for (final r in sortedRatings) {
    final key = _dayKey(_localDate(r.createdAt));
    if (key.compareTo(range.endKey) > 0) continue;
    if (key.compareTo(range.startKey) <= 0) {
      baseline = r;
    } else {
      inRange.add(r);
    }
  }

  final points = <PdfBeliefPoint>[
    if (baseline != null)
      PdfBeliefPoint(
        value: baseline.value,
        date: DateTime.fromMillisecondsSinceEpoch(baseline.createdAt),
        isBaseline: true,
      ),
    for (var i = 0; i < inRange.length; i++)
      PdfBeliefPoint(
        value: inRange[i].value,
        date: DateTime.fromMillisecondsSinceEpoch(inRange[i].createdAt),
        isBaseline: baseline == null && i == 0,
      ),
  ];

  return (history: points, rescored: points.length >= 2);
}

const _exerciseOrder = [
  ExerciseKeys.controlCheck,
  ExerciseKeys.bodyFeelings,
  ExerciseKeys.detective,
  ExerciseKeys.predictOutcome,
  ExerciseKeys.braceYourself,
];

List<PdfExerciseSummary> _decodeExercises(
  Map<String, ExerciseRecord>? recordsByKey,
) {
  if (recordsByKey == null || recordsByKey.isEmpty) return const [];
  final result = <PdfExerciseSummary>[];
  for (final key in _exerciseOrder) {
    final record = recordsByKey[key];
    if (record == null) continue;
    result.add(_decodeSingleExercise(record));
  }
  return result;
}

PdfExerciseSummary _decodeSingleExercise(ExerciseRecord record) {
  switch (record.exercise) {
    case ExerciseKeys.controlCheck:
      final a = ControlCheckAnswers.fromJson(record.answers);
      final d = controlCheckParts.evaluate(record.answers);
      final fields = <PdfExerciseField>[
        if (a.control != null)
          PdfExerciseField(
            label: 'Control',
            value: switch (a.control!) {
              ControlLevel.inControl => 'In my control',
              ControlLevel.partly => 'Partly in my control',
              ControlLevel.outside => 'Outside my control',
            },
          ),
        if (a.reason.isNotEmpty)
          PdfExerciseField(label: 'Why', value: a.reason),
        if (a.letGo.isNotEmpty)
          PdfExerciseField(label: 'Letting go', value: a.letGo),
      ];
      return _buildExerciseSummary(record.exercise, d, fields);

    case ExerciseKeys.bodyFeelings:
      final a = BodyFeelingsAnswers.fromJson(record.answers);
      final d = bodyFeelingsParts.evaluate(record.answers);
      final fields = <PdfExerciseField>[
        if (a.strength != null)
          PdfExerciseField(label: 'Overall strength', value: a.strength!.label),
        for (final p in a.places)
          PdfExerciseField(
            label: p.place.label,
            value: p.text.isEmpty ? 'Selected' : p.text,
          ),
      ];
      return _buildExerciseSummary(record.exercise, d, fields);

    case ExerciseKeys.detective:
      final a = DetectiveAnswers.fromJson(record.answers);
      final d = detectiveParts.evaluate(record.answers);
      final fields = <PdfExerciseField>[
        if (a.trueClues.isNotEmpty)
          PdfExerciseField(
            label: 'Clues that make it feel true',
            value: a.trueClues.join('; '),
          ),
        if (a.disproveClues.isNotEmpty)
          PdfExerciseField(
            label: 'Clues that disprove it',
            value: a.disproveClues.join('; '),
          ),
        if (a.statement.isNotEmpty)
          PdfExerciseField(label: 'Realistic thought', value: a.statement),
      ];
      return _buildExerciseSummary(record.exercise, d, fields);

    case ExerciseKeys.predictOutcome:
      final a = PredictOutcomeAnswers.fromJson(record.answers);
      final d = predictOutcomeParts.evaluate(record.answers);
      final fields = <PdfExerciseField>[
        if (a.worst.isNotEmpty)
          PdfExerciseField(label: 'Worst', value: a.worst),
        if (a.best.isNotEmpty) PdfExerciseField(label: 'Best', value: a.best),
        if (a.likely.isNotEmpty)
          PdfExerciseField(label: 'Most likely', value: a.likely),
      ];
      return _buildExerciseSummary(record.exercise, d, fields);

    case ExerciseKeys.braceYourself:
      final a = BraceYourselfAnswers.fromJson(record.answers);
      final d = braceYourselfParts.evaluate(record.answers);
      final fields = <PdfExerciseField>[
        if (a.action.isNotEmpty)
          PdfExerciseField(label: 'What I will do', value: a.action),
        for (var i = 0; i < a.solutions.length; i++)
          PdfExerciseField(
            label: 'Solution ${i + 1}',
            value: [
              if (a.solutions[i].solution.isNotEmpty) a.solutions[i].solution,
              if (a.solutions[i].pros.isNotEmpty)
                'Pros: ${a.solutions[i].pros}',
              if (a.solutions[i].cons.isNotEmpty)
                'Cons: ${a.solutions[i].cons}',
            ].join(' | '),
          ),
      ];
      return _buildExerciseSummary(record.exercise, d, fields);

    default:
      return PdfExerciseSummary(
        key: record.exercise,
        title: _exerciseTitle(record.exercise),
        done: 0,
        total: 0,
        fields: const [],
      );
  }
}

PdfExerciseSummary _buildExerciseSummary(
  String key,
  Doneness doneness,
  List<PdfExerciseField> fields,
) => PdfExerciseSummary(
  key: key,
  title: _exerciseTitle(key),
  done: doneness.done,
  total: doneness.total,
  fields: fields,
);

String _exerciseTitle(String key) => switch (key) {
  ExerciseKeys.controlCheck => 'Control check',
  ExerciseKeys.bodyFeelings => 'Body feelings',
  ExerciseKeys.detective => 'Detective',
  ExerciseKeys.predictOutcome => 'Predict the outcome',
  ExerciseKeys.braceYourself => 'Brace yourself',
  _ => key,
};

DateTime _localDate(int epochMs) {
  final dt = DateTime.fromMillisecondsSinceEpoch(epochMs);
  return DateTime(dt.year, dt.month, dt.day);
}

String _dayKey(DateTime d) {
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

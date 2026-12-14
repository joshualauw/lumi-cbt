import 'dart:convert';

import '../../../db/app_database.dart';
import '../../../db/daos/backup_dao.dart';
import '../../../db/legacy/retired_exercise_keys.dart';
import '../../../db/tables/thoughts.dart' show ThoughtPriority;
import '../../diary/logic/daily_basics.dart'
    show EatingQuality, MovementLevel, isValidSleepHours;
import '../../diary/logic/diary_day.dart' show parseDayKey;
import '../../exercises/logic/exercise_keys.dart';
import '../../../db/legacy/legacy_brace_yourself_split.dart';

/// The version of the backup file layout this app writes and reads.
const int backupFormatVersion = 1;

/// The `app` marker every Lumi backup carries.
const String backupAppMarker = 'lumi';

/// The backup as pretty-printed JSON. Every stored field is kept, ids
/// included, so each rating and record stays tied to its thought, and exercise
/// answers are the stored text untouched.
String encodeBackup(DatabaseSnapshot snapshot, DateTime exportedAt) {
  final map = <String, Object?>{
    'app': backupAppMarker,
    'formatVersion': backupFormatVersion,
    'exportedAt': exportedAt.millisecondsSinceEpoch,
    'thoughts': [
      for (final t in snapshot.thoughts)
        {
          'id': t.id,
          'situation': t.situation,
          'anxiousThought': t.anxiousThought,
          'priority': t.priority?.name,
          'createdAt': t.createdAt,
          'updatedAt': t.updatedAt,
        },
    ],
    'beliefRatings': [
      for (final r in snapshot.beliefRatings)
        {
          'id': r.id,
          'thoughtId': r.thoughtId,
          'value': r.value,
          'createdAt': r.createdAt,
        },
    ],
    'exerciseRecords': [
      for (final r in snapshot.exerciseRecords)
        {
          'id': r.id,
          'thoughtId': r.thoughtId,
          'exercise': r.exercise,
          'answers': r.answers,
          'createdAt': r.createdAt,
          'updatedAt': r.updatedAt,
        },
    ],
    'supplementItems': [
      for (final i in snapshot.supplementItems)
        {
          'id': i.id,
          'supplement': i.supplement,
          'title': i.title,
          'details': i.details,
          'createdAt': i.createdAt,
          'updatedAt': i.updatedAt,
        },
    ],
    'diaryEntries': [
      for (final e in snapshot.diaryEntries)
        {
          'id': e.id,
          'day': e.day,
          'mood': e.mood,
          'text': e.body,
          'createdAt': e.createdAt,
          'updatedAt': e.updatedAt,
        },
    ],
    'exposures': [
      for (final e in snapshot.exposures)
        {
          'id': e.id,
          'thoughtId': e.thoughtId,
          'day': e.day,
          'score': e.score,
          'note': e.note,
          'createdAt': e.createdAt,
          'updatedAt': e.updatedAt,
        },
    ],
    'dailyBasics': [
      for (final b in snapshot.dailyBasics)
        {
          'id': b.id,
          'day': b.day,
          'sleepHours': b.sleepHours,
          'sleepStart': b.sleepStart,
          'sleepEnd': b.sleepEnd,
          'sleepNote': b.sleepNote,
          'movement': b.movement,
          'movementNote': b.movementNote,
          'eating': b.eating,
          'eatingNote': b.eatingNote,
          'createdAt': b.createdAt,
          'updatedAt': b.updatedAt,
        },
    ],
    'exposureComparisons': [
      for (final c in snapshot.exposureComparisons)
        {
          'id': c.id,
          'exposureId': c.exposureId,
          'exercise': c.exercise,
          'text': c.body,
          'createdAt': c.createdAt,
          'updatedAt': c.updatedAt,
        },
    ],
  };
  return const JsonEncoder.withIndent('  ').convert(map);
}

/// Why a file cannot be imported.
enum BackupProblem { notLumi, newerVersion, damaged }

/// Thrown by [decodeBackup]; [message] is what the user is told.
class BackupFormatException implements Exception {
  const BackupFormatException(this.problem);

  final BackupProblem problem;

  String get message => switch (problem) {
    BackupProblem.notLumi => 'This is not a Lumi backup file',
    BackupProblem.newerVersion =>
      'This backup was made by a newer version of Lumi',
    BackupProblem.damaged => 'This backup file is damaged',
  };
}

/// Reads and checks a backup file. Throws [BackupFormatException] unless it
/// is a Lumi backup of a supported version whose data is sound, so nothing is
/// ever loaded from a bad file. Only the fields named here are read; any other
/// field, such as the old `happenedAt`, is ignored.
DatabaseSnapshot decodeBackup(String text) {
  final Object? root;
  try {
    root = jsonDecode(text);
  } on FormatException {
    throw const BackupFormatException(BackupProblem.notLumi);
  }
  if (root is! Map<String, Object?> || root['app'] != backupAppMarker) {
    throw const BackupFormatException(BackupProblem.notLumi);
  }
  final version = root['formatVersion'];
  if (version is! int || version < 1) _damaged();
  if (version > backupFormatVersion) {
    throw const BackupFormatException(BackupProblem.newerVersion);
  }

  final thoughts = [
    for (final m in _rows(root, 'thoughts'))
      Thought(
        id: _int(m, 'id'),
        situation: _string(m, 'situation'),
        anxiousThought: _string(m, 'anxiousThought'),
        priority: _priority(m['priority']),
        createdAt: _int(m, 'createdAt'),
        updatedAt: _int(m, 'updatedAt'),
      ),
  ];
  final thoughtIds = {for (final t in thoughts) t.id};
  if (thoughtIds.length != thoughts.length) _damaged();

  final ratings = [
    for (final m in _rows(root, 'beliefRatings'))
      BeliefRating(
        id: _int(m, 'id'),
        thoughtId: _int(m, 'thoughtId'),
        value: _int(m, 'value'),
        createdAt: _int(m, 'createdAt'),
      ),
  ];
  if ({for (final r in ratings) r.id}.length != ratings.length) _damaged();
  for (final r in ratings) {
    if (r.value < 0 || r.value > 10 || !thoughtIds.contains(r.thoughtId)) {
      _damaged();
    }
  }

  // Records of exercises Lumi no longer has are left out, not an error.
  final rawRecords = [
    for (final m in _rows(root, 'exerciseRecords'))
      if (!retiredExerciseKeys.contains(_string(m, 'exercise')))
        ExerciseRecord(
          id: _int(m, 'id'),
          thoughtId: _int(m, 'thoughtId'),
          exercise: _string(m, 'exercise'),
          answers: _string(m, 'answers'),
          createdAt: _int(m, 'createdAt'),
          updatedAt: _int(m, 'updatedAt'),
        ),
  ];
  if ({for (final r in rawRecords) r.id}.length != rawRecords.length) {
    _damaged();
  }
  if ({for (final r in rawRecords) (r.thoughtId, r.exercise)}.length !=
      rawRecords.length) {
    _damaged();
  }
  for (final r in rawRecords) {
    if (!thoughtIds.contains(r.thoughtId)) _damaged();
  }

  final thoughtsWithOutcome = {
    for (final r in rawRecords)
      if (r.exercise == ExerciseKeys.predictOutcome) r.thoughtId,
  };
  var nextRecordId = rawRecords.fold<int>(
    0,
    (maxId, r) => r.id > maxId ? r.id : maxId,
  );
  final records = <ExerciseRecord>[];
  for (final r in rawRecords) {
    if (r.exercise != ExerciseKeys.braceYourself) {
      records.add(r);
      continue;
    }
    final split = splitLegacyBraceYourself(r.answers);
    if (split == null) {
      records.add(r);
      continue;
    }
    var usedOriginalId = false;
    if (split.predictOutcomeJson != null &&
        thoughtsWithOutcome.add(r.thoughtId)) {
      records.add(
        ExerciseRecord(
          id: r.id,
          thoughtId: r.thoughtId,
          exercise: ExerciseKeys.predictOutcome,
          answers: split.predictOutcomeJson!,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
      usedOriginalId = true;
    }
    if (split.braceYourselfJson != null) {
      records.add(
        ExerciseRecord(
          id: usedOriginalId ? ++nextRecordId : r.id,
          thoughtId: r.thoughtId,
          exercise: ExerciseKeys.braceYourself,
          answers: split.braceYourselfJson!,
          createdAt: r.createdAt,
          updatedAt: r.updatedAt,
        ),
      );
    }
  }

  // Optional: a backup made before supplements has no such list.
  final items = [
    for (final m in _optionalRows(root, 'supplementItems'))
      SupplementItem(
        id: _int(m, 'id'),
        supplement: _string(m, 'supplement'),
        title: _string(m, 'title'),
        details: _optionalString(m, 'details'),
        createdAt: _int(m, 'createdAt'),
        updatedAt: _int(m, 'updatedAt'),
      ),
  ];
  if ({for (final i in items) i.id}.length != items.length) _damaged();

  // Optional: a backup made before the diary has no such list.
  final diary = [
    for (final m in _optionalRows(root, 'diaryEntries'))
      DiaryEntry(
        id: _int(m, 'id'),
        day: _string(m, 'day'),
        mood: _int(m, 'mood'),
        body: _optionalString(m, 'text'),
        createdAt: _int(m, 'createdAt'),
        updatedAt: _int(m, 'updatedAt'),
      ),
  ];
  if ({for (final e in diary) e.id}.length != diary.length) _damaged();
  if ({for (final e in diary) e.day}.length != diary.length) _damaged();
  for (final e in diary) {
    if (parseDayKey(e.day) == null || e.mood < 0 || e.mood > 5) _damaged();
  }

  // Optional: a backup made before exposures has no such list.
  final exposures = [
    for (final m in _optionalRows(root, 'exposures'))
      Exposure(
        id: _int(m, 'id'),
        thoughtId: _int(m, 'thoughtId'),
        day: _string(m, 'day'),
        score: _int(m, 'score'),
        note: _optionalString(m, 'note'),
        createdAt: _int(m, 'createdAt'),
        updatedAt: _int(m, 'updatedAt'),
      ),
  ];
  if ({for (final e in exposures) e.id}.length != exposures.length) _damaged();
  if ({for (final e in exposures) (e.thoughtId, e.day)}.length !=
      exposures.length) {
    _damaged();
  }
  for (final e in exposures) {
    if (!thoughtIds.contains(e.thoughtId) ||
        parseDayKey(e.day) == null ||
        e.score < 0 ||
        e.score > 10) {
      _damaged();
    }
  }

  // Optional: a backup made before daily basics has no such list.
  final dailyBasics = [
    for (final m in _optionalRows(root, 'dailyBasics'))
      DailyBasicsLog(
        id: _int(m, 'id'),
        day: _string(m, 'day'),
        sleepHours: _optionalSleepHours(m, 'sleepHours'),
        sleepStart: _optionalInt(m, 'sleepStart'),
        sleepEnd: _optionalInt(m, 'sleepEnd'),
        sleepNote: _optionalString(m, 'sleepNote'),
        movement: _optionalMovement(m, 'movement'),
        movementNote: _optionalString(m, 'movementNote'),
        eating: _optionalEating(m, 'eating'),
        eatingNote: _optionalString(m, 'eatingNote'),
        createdAt: _int(m, 'createdAt'),
        updatedAt: _int(m, 'updatedAt'),
      ),
  ];
  if ({for (final b in dailyBasics) b.id}.length != dailyBasics.length) {
    _damaged();
  }
  if ({for (final b in dailyBasics) b.day}.length != dailyBasics.length) {
    _damaged();
  }
  for (final b in dailyBasics) {
    if (parseDayKey(b.day) == null) _damaged();
    if (b.sleepStart != null &&
        b.sleepEnd != null &&
        b.sleepEnd! <= b.sleepStart!) {
      _damaged();
    }
  }

  // Optional: a backup made before exposure comparisons has no such list.
  final exposureIds = {for (final e in exposures) e.id};
  final rawComparisons = _optionalRows(root, 'exposureComparisons');
  final comparisons = <ExposureComparison>[];
  final seenComparisonIds = <int>{};
  final seenComparisonPairs = <(int, String)>{};
  for (final m in rawComparisons) {
    final id = _int(m, 'id');
    final exposureId = _int(m, 'exposureId');
    final exercise = _string(m, 'exercise');
    final body = _string(m, 'text').trim();
    final createdAt = _int(m, 'createdAt');
    final updatedAt = _int(m, 'updatedAt');
    if (retiredExerciseKeys.contains(exercise)) continue;
    if (exercise.isEmpty || body.isEmpty || !exposureIds.contains(exposureId)) {
      _damaged();
    }
    if (!seenComparisonIds.add(id) ||
        !seenComparisonPairs.add((exposureId, exercise))) {
      _damaged();
    }
    comparisons.add(
      ExposureComparison(
        id: id,
        exposureId: exposureId,
        exercise: exercise,
        body: body,
        createdAt: createdAt,
        updatedAt: updatedAt,
      ),
    );
  }

  return DatabaseSnapshot(
    thoughts: thoughts,
    beliefRatings: ratings,
    exerciseRecords: records,
    supplementItems: items,
    diaryEntries: diary,
    exposures: exposures,
    exposureComparisons: comparisons,
    dailyBasics: dailyBasics,
  );
}

Never _damaged() => throw const BackupFormatException(BackupProblem.damaged);

List<Map<String, Object?>> _rows(Map<String, Object?> root, String key) {
  final list = root[key];
  if (list is! List<Object?>) _damaged();
  return [
    for (final item in list)
      if (item is Map<String, Object?>) item else _damaged(),
  ];
}

/// Rows of a list that older backups do not have: absent means none.
List<Map<String, Object?>> _optionalRows(
  Map<String, Object?> root,
  String key,
) {
  if (!root.containsKey(key) || root[key] == null) return const [];
  return _rows(root, key);
}

/// Text that defaults to empty when absent.
String _optionalString(Map<String, Object?> m, String key) {
  final value = m[key];
  if (value == null) return '';
  return value is String ? value : _damaged();
}

int _int(Map<String, Object?> m, String key) {
  final value = m[key];
  return value is int ? value : _damaged();
}

int? _optionalInt(Map<String, Object?> m, String key) {
  final value = m[key];
  if (value == null) return null;
  return value is int ? value : _damaged();
}

String _string(Map<String, Object?> m, String key) {
  final value = m[key];
  return value is String ? value : _damaged();
}

ThoughtPriority? _priority(Object? value) {
  if (value == null) return null;
  if (value is! String) _damaged();
  for (final p in ThoughtPriority.values) {
    if (p.name == value) return p;
  }
  _damaged();
}

double? _optionalSleepHours(Map<String, Object?> m, String key) {
  final value = m[key];
  if (value == null) return null;
  if (value is! num) _damaged();
  final hours = value.toDouble();
  if (!isValidSleepHours(hours)) _damaged();
  return hours;
}

String? _optionalMovement(Map<String, Object?> m, String key) {
  final value = m[key];
  if (value == null) return null;
  if (value is! String || MovementLevel.fromName(value) == null) _damaged();
  return value;
}

String? _optionalEating(Map<String, Object?> m, String key) {
  final value = m[key];
  if (value == null) return null;
  if (value is! String || EatingQuality.fromName(value) == null) _damaged();
  return value;
}

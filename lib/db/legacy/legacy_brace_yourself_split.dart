import 'dart:convert';

import '../../features/exercises/logic/predict_outcome_answers.dart';

/// Result of splitting a legacy `brace_yourself` JSON record into
/// `predict_outcome` and `brace_yourself` payloads.
typedef LegacyBraceSplit = ({
  String? predictOutcomeJson,
  String? braceYourselfJson,
});

/// Splits a legacy `brace_yourself` JSON payload (`{action, worst, best, likely}`)
/// into separate `predict_outcome` and `brace_yourself` JSON strings.
///
/// Returns `null` when [source] is not a legacy payload (e.g. malformed JSON,
/// already carries `solutions`, or has none of `worst`/`best`/`likely`).
LegacyBraceSplit? splitLegacyBraceYourself(String? source) {
  if (source == null) return null;
  final Object? decoded;
  try {
    decoded = jsonDecode(source);
  } on FormatException {
    return null;
  }
  if (decoded is! Map<String, Object?>) return null;
  final map = decoded;
  if (map.containsKey('solutions')) return null;

  final hasLegacyKey =
      map.containsKey('worst') ||
      map.containsKey('best') ||
      map.containsKey('likely');
  if (!hasLegacyKey) return null;

  String text(String key) {
    final value = map[key];
    return value is String ? value.trim() : '';
  }

  final action = text('action');
  final worst = text('worst');
  final best = text('best');
  final likely = text('likely');

  final hasOutcome =
      worst.isNotEmpty || best.isNotEmpty || likely.isNotEmpty;
  final hasAction = action.isNotEmpty;
  final allEmpty = !hasOutcome && !hasAction;

  return (
    predictOutcomeJson: (hasOutcome || allEmpty)
        ? PredictOutcomeAnswers(
            worst: worst,
            best: best,
            likely: likely,
          ).toJson()
        : null,
    braceYourselfJson: hasAction
        ? jsonEncode({'action': action, 'solutions': const <Object?>[]})
        : null,
  );
}

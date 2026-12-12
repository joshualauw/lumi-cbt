import 'dart:convert';

/// What the user wrote in Predict the outcome: the worst, the best, and the
/// most likely thing that could happen.
class PredictOutcomeAnswers {
  const PredictOutcomeAnswers({
    this.worst = '',
    this.best = '',
    this.likely = '',
  });

  static const PredictOutcomeAnswers empty = PredictOutcomeAnswers();

  final String worst;
  final String best;
  final String likely;

  /// The answers as JSON text, for storing. The field names are never renamed.
  String toJson() => jsonEncode({
    'worst': worst,
    'best': best,
    'likely': likely,
  });

  /// Reads answers stored by [toJson]. Missing, malformed or unexpected data
  /// gives [empty] (or empty parts) instead of an error, so a bad record
  /// opens as a blank form.
  factory PredictOutcomeAnswers.fromJson(String? source) {
    if (source == null) return empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) return empty;
      String text(String key) =>
          decoded[key] is String ? decoded[key]! as String : '';
      return PredictOutcomeAnswers(
        worst: text('worst'),
        best: text('best'),
        likely: text('likely'),
      );
    } on FormatException {
      return empty;
    }
  }
}

/// Trims every text. Nothing is required, so nothing is rejected.
PredictOutcomeAnswers cleanPredictOutcome({
  required String worst,
  required String best,
  required String likely,
}) => PredictOutcomeAnswers(
  worst: worst.trim(),
  best: best.trim(),
  likely: likely.trim(),
);

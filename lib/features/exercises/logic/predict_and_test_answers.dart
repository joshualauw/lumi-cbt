import 'dart:convert';

/// Whether what happened matched the prediction. Stored by name, so never
/// rename or reorder these values.
enum PredictionRight { asPredicted, partly, notAsPredicted }

/// What the user wrote in Predict and test: the test they plan, what they
/// predict, and, once they say they tested it, what actually happened and
/// whether the prediction was right.
class PredictAndTestAnswers {
  const PredictAndTestAnswers({
    this.plan = '',
    this.prediction = '',
    this.tested = false,
    this.outcome = '',
    this.right,
  });

  static const PredictAndTestAnswers empty = PredictAndTestAnswers();

  final String plan;
  final String prediction;

  /// Whether the user says they tested it. The outcome and [right] are only
  /// kept while this is true.
  final bool tested;
  final String outcome;
  final PredictionRight? right;

  /// The answers as JSON text, for storing.
  String toJson() => jsonEncode({
    'plan': plan,
    'prediction': prediction,
    'tested': tested,
    'outcome': outcome,
    'right': right?.name,
  });

  /// Reads answers stored by [toJson]. Missing, malformed or unexpected data
  /// gives [empty] (or empty parts) instead of an error, so a bad record
  /// opens as a blank form.
  factory PredictAndTestAnswers.fromJson(String? source) {
    if (source == null) return empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) return empty;
      String text(String key) =>
          decoded[key] is String ? decoded[key]! as String : '';
      return PredictAndTestAnswers(
        plan: text('plan'),
        prediction: text('prediction'),
        tested: decoded['tested'] == true,
        outcome: text('outcome'),
        right: PredictionRight.values
            .where((r) => r.name == decoded['right'])
            .firstOrNull,
      );
    } on FormatException {
      return empty;
    }
  }
}

/// Trims every text. Nothing is required. When [tested] is false the outcome
/// and [right] are not saved, even if they were filled in earlier.
PredictAndTestAnswers cleanPredictAndTest({
  required String plan,
  required String prediction,
  required bool tested,
  required String outcome,
  required PredictionRight? right,
}) => PredictAndTestAnswers(
  plan: plan.trim(),
  prediction: prediction.trim(),
  tested: tested,
  outcome: tested ? outcome.trim() : '',
  right: tested ? right : null,
);

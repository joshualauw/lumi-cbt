import 'dart:convert';

/// What the user wrote in Brace yourself: what they will do if forced into
/// the situation again, and the worst, the best and the most likely thing
/// that could happen.
class BraceYourselfAnswers {
  const BraceYourselfAnswers({
    this.action = '',
    this.worst = '',
    this.best = '',
    this.likely = '',
  });

  static const BraceYourselfAnswers empty = BraceYourselfAnswers();

  final String action;
  final String worst;
  final String best;
  final String likely;

  /// The answers as JSON text, for storing. The names are never renamed.
  String toJson() => jsonEncode({
    'action': action,
    'worst': worst,
    'best': best,
    'likely': likely,
  });

  /// Reads answers stored by [toJson]. Missing, malformed or unexpected data
  /// gives [empty] (or empty parts) instead of an error, so a bad record
  /// opens as a blank form.
  factory BraceYourselfAnswers.fromJson(String? source) {
    if (source == null) return empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) return empty;
      String text(String key) =>
          decoded[key] is String ? decoded[key]! as String : '';
      return BraceYourselfAnswers(
        action: text('action'),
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
BraceYourselfAnswers cleanBraceYourself({
  required String action,
  required String worst,
  required String best,
  required String likely,
}) => BraceYourselfAnswers(
  action: action.trim(),
  worst: worst.trim(),
  best: best.trim(),
  likely: likely.trim(),
);

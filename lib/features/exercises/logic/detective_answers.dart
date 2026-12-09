import 'dart:convert';

/// What the user wrote in Detective: clues that make the thought feel true,
/// clues that disprove it, and a realistic thought or self-statement.
class DetectiveAnswers {
  const DetectiveAnswers({
    this.trueClues = const [],
    this.disproveClues = const [],
    this.statement = '',
  });

  static const DetectiveAnswers empty = DetectiveAnswers();

  final List<String> trueClues;
  final List<String> disproveClues;
  final String statement;

  /// The answers as JSON text, for storing.
  String toJson() => jsonEncode({
    'trueClues': trueClues,
    'disproveClues': disproveClues,
    'statement': statement,
  });

  /// Reads answers stored by [toJson]. Missing, malformed or unexpected data
  /// gives [empty] (or empty parts) instead of an error, so a bad record
  /// opens as a blank form.
  factory DetectiveAnswers.fromJson(String? source) {
    if (source == null) return empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) return empty;
      return DetectiveAnswers(
        trueClues: _strings(decoded['trueClues']),
        disproveClues: _strings(decoded['disproveClues']),
        statement: decoded['statement'] is String
            ? decoded['statement']! as String
            : '',
      );
    } on FormatException {
      return empty;
    }
  }

  static List<String> _strings(Object? value) {
    if (value is! List<Object?>) return const [];
    return [
      for (final item in value)
        if (item is String) item,
    ];
  }
}

/// Trims everything and drops blank clues. Nothing is required: an empty form
/// gives empty answers.
DetectiveAnswers cleanDetective({
  required List<String> trueClues,
  required List<String> disproveClues,
  required String statement,
}) => DetectiveAnswers(
  trueClues: _clean(trueClues),
  disproveClues: _clean(disproveClues),
  statement: statement.trim(),
);

List<String> _clean(List<String> clues) => [
  for (final clue in clues)
    if (clue.trim().isNotEmpty) clue.trim(),
];

import 'dart:convert';

/// One possible solution in Brace yourself, with its pros and cons.
class BraceSolution {
  const BraceSolution({this.solution = '', this.pros = '', this.cons = ''});

  final String solution;
  final String pros;
  final String cons;

  bool get hasText =>
      solution.trim().isNotEmpty ||
      pros.trim().isNotEmpty ||
      cons.trim().isNotEmpty;

  Map<String, String> toMap() => {
    'solution': solution,
    'pros': pros,
    'cons': cons,
  };

  factory BraceSolution.fromMap(Map<String, Object?> map) {
    String text(String key) => map[key] is String ? map[key]! as String : '';
    return BraceSolution(
      solution: text('solution'),
      pros: text('pros'),
      cons: text('cons'),
    );
  }
}

/// What the user wrote in Brace yourself: what they will do if forced into
/// the situation again, and possible solutions with their pros and cons.
class BraceYourselfAnswers {
  const BraceYourselfAnswers({this.action = '', this.solutions = const []});

  static const BraceYourselfAnswers empty = BraceYourselfAnswers();

  final String action;
  final List<BraceSolution> solutions;

  /// The answers as JSON text, for storing. The field names are never renamed.
  String toJson() => jsonEncode({
    'action': action,
    'solutions': [for (final s in solutions) s.toMap()],
  });

  /// Reads answers stored by [toJson]. Missing, malformed or unexpected data
  /// gives [empty] (or empty parts) instead of an error, so a bad record
  /// opens as a blank form.
  factory BraceYourselfAnswers.fromJson(String? source) {
    if (source == null) return empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) return empty;
      final action = decoded['action'] is String
          ? decoded['action']! as String
          : '';
      return BraceYourselfAnswers(
        action: action,
        solutions: _parseSolutions(decoded['solutions']),
      );
    } on FormatException {
      return empty;
    }
  }

  static List<BraceSolution> _parseSolutions(Object? value) {
    if (value is! List<Object?>) return const [];
    return [
      for (final item in value)
        if (item is Map<String, Object?>) BraceSolution.fromMap(item),
    ];
  }
}

/// Trims every text and drops solution cards whose solution, pros and cons
/// are all empty. Nothing is required, so nothing is rejected.
BraceYourselfAnswers cleanBraceYourself({
  required String action,
  required List<BraceSolution> solutions,
}) => BraceYourselfAnswers(
  action: action.trim(),
  solutions: [
    for (final s in solutions)
      if (s.hasText)
        BraceSolution(
          solution: s.solution.trim(),
          pros: s.pros.trim(),
          cons: s.cons.trim(),
        ),
  ],
);

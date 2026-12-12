/// Whether one part of an exercise has something written, still lacks it, or
/// does not apply to the answers at hand.
enum PartState { filled, missing, notApplicable }

/// One part of an exercise and its state.
class PartStatus {
  const PartStatus({
    required this.key,
    required this.label,
    required this.state,
  });

  final String key;
  final String label;
  final PartState state;
}

/// How far along a saved exercise is: its parts, in order, each with a state.
class Doneness {
  const Doneness(this.parts);

  final List<PartStatus> parts;

  /// Parts that have something written.
  int get done => parts.where((p) => p.state == PartState.filled).length;

  /// Parts that apply; parts that do not apply count in neither number.
  int get total =>
      parts.where((p) => p.state != PartState.notApplicable).length;

  /// The parts that apply and are still empty, in order.
  List<PartStatus> get missing => [
    for (final p in parts)
      if (p.state == PartState.missing) p,
  ];

  bool get isComplete => total > 0 && done == total;
}

/// One named part of an exercise, checked against that exercise's answers.
/// The key never changes once records exist; the label is the text the intro
/// page shows.
class ExercisePart<A> {
  const ExercisePart({
    required this.key,
    required this.label,
    required this.isFilled,
    this.applies,
  });

  final String key;
  final String label;
  final bool Function(A answers) isFilled;

  /// Null means the part always applies.
  final bool Function(A answers)? applies;
}

/// What the catalog and the intro sheet see of an exercise's parts, without
/// knowing the exercise's answers type.
abstract class ExercisePartList {
  List<String> get labels;

  /// The doneness of saved answers text. Unreadable text counts as empty.
  Doneness evaluate(String answersJson);
}

/// An exercise's ordered parts, typed to its answers class.
class ExerciseParts<A> implements ExercisePartList {
  const ExerciseParts({required this.parts, required this.parse});

  final List<ExercisePart<A>> parts;

  /// Reads saved answers text; the answers class's `fromJson`.
  final A Function(String? source) parse;

  @override
  List<String> get labels => [for (final p in parts) p.label];

  @override
  Doneness evaluate(String answersJson) {
    final answers = parse(answersJson);
    return Doneness([
      for (final p in parts)
        PartStatus(
          key: p.key,
          label: p.label,
          state: !(p.applies?.call(answers) ?? true)
              ? PartState.notApplicable
              : p.isFilled(answers)
              ? PartState.filled
              : PartState.missing,
        ),
    ]);
  }
}

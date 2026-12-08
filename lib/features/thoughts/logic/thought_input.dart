enum ThoughtField { situation, anxiousThought, happenedAt, rating }

typedef ThoughtFieldErrors = Map<ThoughtField, String>;

/// Checked text and when it happened (epoch milliseconds), trimmed. Present
/// only when the rules pass.
class ThoughtText {
  const ThoughtText({
    required this.situation,
    required this.anxiousThought,
    required this.happenedAt,
  });

  final String situation;
  final String anxiousThought;
  final int happenedAt;
}

class NewThoughtInput extends ThoughtText {
  const NewThoughtInput({
    required super.situation,
    required super.anxiousThought,
    required super.happenedAt,
    required this.rating,
  });

  final int rating;
}

class ValidationResult<T> {
  const ValidationResult.success(T this.data) : errors = const {};
  const ValidationResult.failure(this.errors) : data = null;

  final T? data;
  final ThoughtFieldErrors errors;

  bool get isValid => data != null;
}

const situationRequiredMessage = 'Describe the situation';
const anxiousThoughtRequiredMessage = 'Write the thought';
const happenedAtFutureMessage = 'Choose a time that is not in the future';
const ratingRequiredMessage = 'Choose a rating';
const ratingInvalidMessage = 'Choose a rating from 0 to 10';

ThoughtFieldErrors _textErrors(String situation, String anxiousThought) {
  return {
    if (situation.trim().isEmpty)
      ThoughtField.situation: situationRequiredMessage,
    if (anxiousThought.trim().isEmpty)
      ThoughtField.anxiousThought: anxiousThoughtRequiredMessage,
  };
}

/// A moment later than [now] has not happened yet. [now] is epoch
/// milliseconds and defaults to the current time.
ThoughtFieldErrors _happenedAtErrors(int happenedAt, int? now) {
  final current = now ?? DateTime.now().millisecondsSinceEpoch;
  return {
    if (happenedAt > current) ThoughtField.happenedAt: happenedAtFutureMessage,
  };
}

/// Rules for editing: both text fields are required (spaces only counts as
/// empty) and the time it happened is not in the future.
ValidationResult<ThoughtText> validateThoughtText({
  required String situation,
  required String anxiousThought,
  required int happenedAt,
  int? now,
}) {
  final errors = {
    ..._textErrors(situation, anxiousThought),
    ..._happenedAtErrors(happenedAt, now),
  };
  if (errors.isNotEmpty) return ValidationResult.failure(errors);
  return ValidationResult.success(
    ThoughtText(
      situation: situation.trim(),
      anxiousThought: anxiousThought.trim(),
      happenedAt: happenedAt,
    ),
  );
}

/// Rules for capture: the edit rules, plus a belief rating the user has
/// chosen, a whole number from 0 to 10. A `null` rating means none is chosen
/// yet.
ValidationResult<NewThoughtInput> validateNewThought({
  required String situation,
  required String anxiousThought,
  required int happenedAt,
  required int? rating,
  int? now,
}) {
  final errors = {
    ..._textErrors(situation, anxiousThought),
    ..._happenedAtErrors(happenedAt, now),
  };
  if (rating == null) {
    errors[ThoughtField.rating] = ratingRequiredMessage;
  } else if (rating < 0 || rating > 10) {
    errors[ThoughtField.rating] = ratingInvalidMessage;
  }
  if (errors.isNotEmpty || rating == null) {
    return ValidationResult.failure(errors);
  }
  return ValidationResult.success(
    NewThoughtInput(
      situation: situation.trim(),
      anxiousThought: anxiousThought.trim(),
      happenedAt: happenedAt,
      rating: rating,
    ),
  );
}

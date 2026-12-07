/// Which field a validation message belongs to.
enum ThoughtField { situation, anxiousThought, rating }

/// One message per invalid field.
typedef ThoughtFieldErrors = Map<ThoughtField, String>;

/// Checked text, trimmed. Present only when the text rules pass.
class ThoughtText {
  const ThoughtText({required this.situation, required this.anxiousThought});

  final String situation;
  final String anxiousThought;
}

/// Checked text and rating for a new thought.
class NewThoughtInput extends ThoughtText {
  const NewThoughtInput({
    required super.situation,
    required super.anxiousThought,
    required this.rating,
  });

  final int rating;
}

/// Either the checked [data] or the per-field [errors].
class ValidationResult<T> {
  const ValidationResult.success(T this.data) : errors = const {};
  const ValidationResult.failure(this.errors) : data = null;

  final T? data;
  final ThoughtFieldErrors errors;

  bool get isValid => data != null;
}

const situationRequiredMessage = 'Describe the situation';
const anxiousThoughtRequiredMessage = 'Write the thought';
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

/// Rules for editing: both text fields are required, spaces only counts as
/// empty.
ValidationResult<ThoughtText> validateThoughtText({
  required String situation,
  required String anxiousThought,
}) {
  final errors = _textErrors(situation, anxiousThought);
  if (errors.isNotEmpty) return ValidationResult.failure(errors);
  return ValidationResult.success(
    ThoughtText(
      situation: situation.trim(),
      anxiousThought: anxiousThought.trim(),
    ),
  );
}

/// Rules for capture: the text rules, plus a belief rating the user has
/// chosen, a whole number from 0 to 10. A `null` rating means none is chosen
/// yet.
ValidationResult<NewThoughtInput> validateNewThought({
  required String situation,
  required String anxiousThought,
  required int? rating,
}) {
  final errors = {..._textErrors(situation, anxiousThought)};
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
      rating: rating,
    ),
  );
}

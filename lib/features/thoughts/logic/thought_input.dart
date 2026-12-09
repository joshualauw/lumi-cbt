import '../../../db/tables/thoughts.dart' show ThoughtPriority;

enum ThoughtField { situation, anxiousThought, rating, priority }

typedef ThoughtFieldErrors = Map<ThoughtField, String>;

/// Checked text, trimmed. Present only when the rules pass.
class ThoughtText {
  const ThoughtText({required this.situation, required this.anxiousThought});

  final String situation;
  final String anxiousThought;
}

/// A checked edit: the text and a chosen priority.
class ThoughtEdit extends ThoughtText {
  const ThoughtEdit({
    required super.situation,
    required super.anxiousThought,
    required this.priority,
  });

  final ThoughtPriority priority;
}

class NewThoughtInput extends ThoughtEdit {
  const NewThoughtInput({
    required super.situation,
    required super.anxiousThought,
    required super.priority,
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
const ratingRequiredMessage = 'Choose a rating';
const priorityRequiredMessage = 'Choose a priority';
const ratingInvalidMessage = 'Choose a rating from 0 to 10';

ThoughtFieldErrors _textErrors(String situation, String anxiousThought) {
  return {
    if (situation.trim().isEmpty)
      ThoughtField.situation: situationRequiredMessage,
    if (anxiousThought.trim().isEmpty)
      ThoughtField.anxiousThought: anxiousThoughtRequiredMessage,
  };
}

/// Rules for editing: both text fields are required (spaces only counts as
/// empty) and a priority is chosen. A `null` priority means none is chosen
/// yet.
ValidationResult<ThoughtEdit> validateThoughtText({
  required String situation,
  required String anxiousThought,
  required ThoughtPriority? priority,
}) {
  final errors = {
    ..._textErrors(situation, anxiousThought),
    if (priority == null) ThoughtField.priority: priorityRequiredMessage,
  };
  if (errors.isNotEmpty || priority == null) {
    return ValidationResult.failure(errors);
  }
  return ValidationResult.success(
    ThoughtEdit(
      situation: situation.trim(),
      anxiousThought: anxiousThought.trim(),
      priority: priority,
    ),
  );
}

/// Rules for capture: the edit rules, plus a belief rating the user has
/// chosen, a whole number from 0 to 10. A `null` rating means none is chosen
/// yet.
ValidationResult<NewThoughtInput> validateNewThought({
  required String situation,
  required String anxiousThought,
  required ThoughtPriority? priority,
  required int? rating,
}) {
  final errors = {
    ..._textErrors(situation, anxiousThought),
    if (priority == null) ThoughtField.priority: priorityRequiredMessage,
  };
  if (rating == null) {
    errors[ThoughtField.rating] = ratingRequiredMessage;
  } else if (rating < 0 || rating > 10) {
    errors[ThoughtField.rating] = ratingInvalidMessage;
  }
  if (errors.isNotEmpty || rating == null || priority == null) {
    return ValidationResult.failure(errors);
  }
  return ValidationResult.success(
    NewThoughtInput(
      situation: situation.trim(),
      anxiousThought: anxiousThought.trim(),
      priority: priority,
      rating: rating,
    ),
  );
}

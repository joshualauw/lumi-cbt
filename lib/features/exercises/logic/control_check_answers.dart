import 'dart:convert';

/// Shown at the boxes when none is chosen.
const String controlCheckChoiceRequired = 'Choose one';

/// How much of a thought is in the user's control. Stored by name, so never
/// rename or reorder these values.
enum ControlLevel { inControl, partly, outside }

/// What the user wrote in Control check: how much is in their control, why,
/// and what could help them let go of the part that is not.
class ControlCheckAnswers {
  const ControlCheckAnswers({this.control, this.reason = '', this.letGo = ''});

  static const ControlCheckAnswers empty = ControlCheckAnswers();

  /// Null only in [empty], before the user has chosen.
  final ControlLevel? control;
  final String reason;
  final String letGo;

  /// The answers as JSON text, for storing.
  String toJson() =>
      jsonEncode({'control': control?.name, 'reason': reason, 'letGo': letGo});

  /// Reads answers stored by [toJson]. Missing, malformed or unexpected data
  /// gives [empty] (or empty parts) instead of an error, so a bad record
  /// opens as a blank form.
  factory ControlCheckAnswers.fromJson(String? source) {
    if (source == null) return empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) return empty;
      return ControlCheckAnswers(
        control: ControlLevel.values
            .where((level) => level.name == decoded['control'])
            .firstOrNull,
        reason: decoded['reason'] is String ? decoded['reason']! as String : '',
        letGo: decoded['letGo'] is String ? decoded['letGo']! as String : '',
      );
    } on FormatException {
      return empty;
    }
  }
}

/// The outcome of checking the form: cleaned [data], or a [choiceError].
class ControlCheckValidation {
  const ControlCheckValidation._({this.data, this.choiceError});

  final ControlCheckAnswers? data;
  final String? choiceError;
}

/// Requires a choice and trims both texts. The let-go text is kept only when
/// part of the thought is out of the user's control.
ControlCheckValidation validateControlCheck({
  required ControlLevel? control,
  required String reason,
  required String letGo,
}) {
  if (control == null) {
    return const ControlCheckValidation._(
      choiceError: controlCheckChoiceRequired,
    );
  }
  return ControlCheckValidation._(
    data: ControlCheckAnswers(
      control: control,
      reason: reason.trim(),
      letGo: control == ControlLevel.inControl ? '' : letGo.trim(),
    ),
  );
}

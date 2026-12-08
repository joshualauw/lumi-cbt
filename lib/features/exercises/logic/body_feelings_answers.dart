import 'dart:convert';

/// Shown at the places when none is chosen.
const String bodyFeelingsPlaceRequired = 'Choose where you feel it';

/// Where in the body a thought is felt. Stored by name, so never rename or
/// reorder these values. The order here is the order of the places row.
enum BodyPlace {
  head('Head', 'Head feels'),
  throat('Throat', 'Throat feels'),
  chest('Chest', 'Chest feels'),
  stomach('Stomach', 'Stomach feels'),
  hands('Hands', 'Hands feel'),
  legs('Legs', 'Legs feel'),
  allOver('All over', 'All over, it feels');

  const BodyPlace(this.label, this.lead);

  /// The pill's text.
  final String label;

  /// The start of the sentence about this place, used as the label of its
  /// text field; plural places say "feel".
  final String lead;
}

/// How strong the feeling is overall. Stored by name, so never rename or
/// reorder these values.
enum BodyStrength {
  mild('Mild'),
  medium('Medium'),
  strong('Strong');

  const BodyStrength(this.label);

  final String label;
}

/// One chosen place and what the user wrote about how it feels there.
class PlaceText {
  const PlaceText(this.place, [this.text = '']);

  final BodyPlace place;
  final String text;
}

/// What the user wrote in Body feelings: the places where they feel the
/// thought, in their own words, and how strong it is overall.
class BodyFeelingsAnswers {
  const BodyFeelingsAnswers({this.places = const [], this.strength});

  static const BodyFeelingsAnswers empty = BodyFeelingsAnswers();

  final List<PlaceText> places;
  final BodyStrength? strength;

  /// The answers as JSON text, for storing.
  String toJson() => jsonEncode({
    'places': [
      for (final p in places) {'place': p.place.name, 'text': p.text},
    ],
    'strength': strength?.name,
  });

  /// Reads answers stored by [toJson]. Missing, malformed or unexpected data
  /// gives [empty] (or empty parts) instead of an error, so a bad record
  /// opens as a blank form. Parts an older version stored are ignored.
  factory BodyFeelingsAnswers.fromJson(String? source) {
    if (source == null) return empty;
    try {
      final decoded = jsonDecode(source);
      if (decoded is! Map<String, Object?>) return empty;
      return BodyFeelingsAnswers(
        places: _places(decoded['places']),
        strength: BodyStrength.values
            .where((s) => s.name == decoded['strength'])
            .firstOrNull,
      );
    } on FormatException {
      return empty;
    }
  }

  static List<PlaceText> _places(Object? value) {
    if (value is! List<Object?>) return const [];
    final seen = <BodyPlace>{};
    final result = <PlaceText>[];
    for (final item in value) {
      if (item is! Map<String, Object?>) continue;
      final place = BodyPlace.values
          .where((p) => p.name == item['place'])
          .firstOrNull;
      if (place == null || !seen.add(place)) continue;
      final text = item['text'];
      result.add(PlaceText(place, text is String ? text : ''));
    }
    return result;
  }
}

/// The outcome of checking the form: cleaned [data], or a [placesError].
class BodyFeelingsValidation {
  const BodyFeelingsValidation._({this.data, this.placesError});

  final BodyFeelingsAnswers? data;
  final String? placesError;
}

/// Requires a chosen place and trims each text. Only chosen places are kept,
/// in the places row's order; text of a place that is not chosen is dropped.
BodyFeelingsValidation validateBodyFeelings({
  required Set<BodyPlace> places,
  required Map<BodyPlace, String> texts,
  required BodyStrength? strength,
}) {
  if (places.isEmpty) {
    return const BodyFeelingsValidation._(
      placesError: bodyFeelingsPlaceRequired,
    );
  }
  return BodyFeelingsValidation._(
    data: BodyFeelingsAnswers(
      places: [
        for (final place in BodyPlace.values)
          if (places.contains(place))
            PlaceText(place, (texts[place] ?? '').trim()),
      ],
      strength: strength,
    ),
  );
}

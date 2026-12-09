import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/body_feelings_answers.dart';

void main() {
  BodyFeelingsAnswers check({
    Set<BodyPlace> places = const {BodyPlace.head},
    Map<BodyPlace, String> texts = const {},
    BodyStrength? strength,
  }) => cleanBodyFeelings(places: places, texts: texts, strength: strength);

  // BF-010
  test('each place has its own lead phrase for its field label', () {
    expect(
      {for (final place in BodyPlace.values) place: place.lead},
      {
        BodyPlace.head: 'Head feels',
        BodyPlace.throat: 'Throat feels',
        BodyPlace.chest: 'Chest feels',
        BodyPlace.stomach: 'Stomach feels',
        BodyPlace.hands: 'Hands feel',
        BodyPlace.legs: 'Legs feel',
        BodyPlace.allOver: 'All over, it feels',
      },
    );
  });

  group('cleaning', () {
    // BF-040
    test('an empty form gives no places and no strength', () {
      final data = check(places: {});

      expect(data.places, isEmpty);
      expect(data.strength, isNull);
    });

    // BF-041
    test('a strength without a place is kept', () {
      final data = check(places: {}, strength: BodyStrength.strong);

      expect(data.places, isEmpty);
      expect(data.strength, BodyStrength.strong);
    });

    // BF-021, BF-013
    test('a place alone is fine, with empty text and no strength', () {
      final data = check();

      expect(data.places.single.place, BodyPlace.head);
      expect(data.places.single.text, isEmpty);
      expect(data.strength, isNull);
    });

    // BF-036
    test('texts are trimmed', () {
      final result = check(texts: {BodyPlace.head: '  Tight and a bit numb '});

      expect(result.places.single.text, 'Tight and a bit numb');
    });

    // BF-038
    test('a text of only spaces is saved as empty', () {
      final result = check(texts: {BodyPlace.head: '  \n '});

      expect(result.places.single.text, isEmpty);
    });

    test('places are kept in the places row order', () {
      final result = check(
        places: {BodyPlace.legs, BodyPlace.head, BodyPlace.chest},
        texts: {BodyPlace.chest: 'tight', BodyPlace.head: 'hot'},
        strength: BodyStrength.mild,
      );

      final places = result.places;
      expect(places.map((p) => p.place), [
        BodyPlace.head,
        BodyPlace.chest,
        BodyPlace.legs,
      ]);
      expect(places.map((p) => p.text), ['hot', 'tight', '']);
      expect(result.strength, BodyStrength.mild);
    });

    // BF-014
    test('text of a place that is not chosen is not kept', () {
      final result = check(
        places: {BodyPlace.chest},
        texts: {BodyPlace.head: 'numb', BodyPlace.chest: 'tight'},
      );

      expect(result.places.map((p) => p.place), [BodyPlace.chest]);
      expect(result.places.single.text, 'tight');
    });
  });

  group('JSON', () {
    // BF-024
    test('round-trips places, text and strength, keeping the order', () {
      const answers = BodyFeelingsAnswers(
        places: [
          PlaceText(BodyPlace.head, 'Tight and numb'),
          PlaceText(BodyPlace.hands),
        ],
        strength: BodyStrength.medium,
      );

      final back = BodyFeelingsAnswers.fromJson(answers.toJson());

      expect(back.places.map((p) => p.place), [
        BodyPlace.head,
        BodyPlace.hands,
      ]);
      expect(back.places.first.text, 'Tight and numb');
      expect(back.places.last.text, isEmpty);
      expect(back.strength, BodyStrength.medium);
    });

    test('missing or malformed data opens as a blank form', () {
      for (final source in [null, '', 'not json', '[]', '"x"', '{}']) {
        final answers = BodyFeelingsAnswers.fromJson(source);

        expect(answers.places, isEmpty, reason: '$source');
        expect(answers.strength, isNull);
      }
    });

    test('unknown names, wrong types and repeats are ignored', () {
      final answers = BodyFeelingsAnswers.fromJson(
        '{"places":[{"place":"head","text":5},{"place":"elbow","text":"x"},'
        '{"place":"head","text":"again"},"x"],"strength":"huge"}',
      );

      expect(answers.places, hasLength(1));
      expect(answers.places.single.text, isEmpty);
      expect(answers.strength, isNull);
    });

    test('parts saved by an older version are ignored', () {
      final answers = BodyFeelingsAnswers.fromJson(
        '{"places":[{"place":"head","feelings":["numb"]}],'
        '"nothingNoticed":true,"strength":"mild","note":"n"}',
      );

      expect(answers.places.single.place, BodyPlace.head);
      expect(answers.places.single.text, isEmpty);
      expect(answers.strength, BodyStrength.mild);
    });
  });
}

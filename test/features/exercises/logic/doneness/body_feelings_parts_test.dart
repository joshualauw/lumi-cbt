import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/body_feelings_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/body_feelings_parts.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';

Doneness _of(BodyFeelingsAnswers a) => bodyFeelingsParts.evaluate(a.toJson());

void main() {
  test('the parts and their order', () {
    expect(bodyFeelingsParts.labels, [
      'Where you feel it',
      'What it feels like',
      'How strong it is',
    ]);
  });

  test('a place with no text is 1 of 3', () {
    final d = _of(
      const BodyFeelingsAnswers(places: [PlaceText(BodyPlace.head)]),
    );
    expect(d.done, 1);
    expect(d.total, 3);
  });

  test('text on only one of two chosen places counts', () {
    final d = _of(
      const BodyFeelingsAnswers(
        places: [
          PlaceText(BodyPlace.head),
          PlaceText(BodyPlace.chest, 'tight'),
        ],
      ),
    );
    expect(d.parts[1].state, PartState.filled);
  });

  test('a strength counts', () {
    final d = _of(const BodyFeelingsAnswers(strength: BodyStrength.mild));
    expect(d.parts.last.state, PartState.filled);
  });

  test('spaces-only place text does not count', () {
    final d = _of(
      const BodyFeelingsAnswers(places: [PlaceText(BodyPlace.head, '  ')]),
    );
    expect(d.parts[1].state, PartState.missing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/logic/thought_input.dart';

const _now = 10000;

/// A moment that has already happened.
const _past = 4000;

ValidationResult<NewThoughtInput> _newThought({
  String situation = 'situation',
  String anxiousThought = 'thought',
  int happenedAt = _past,
  ThoughtPriority? priority = ThoughtPriority.medium,
  int? rating = 5,
}) => validateNewThought(
  situation: situation,
  anxiousThought: anxiousThought,
  happenedAt: happenedAt,
  priority: priority,
  rating: rating,
  now: _now,
);

ValidationResult<ThoughtEdit> _text({
  String situation = 'situation',
  String anxiousThought = 'thought',
  int happenedAt = _past,
  ThoughtPriority? priority = ThoughtPriority.medium,
}) => validateThoughtText(
  situation: situation,
  anxiousThought: anxiousThought,
  happenedAt: happenedAt,
  priority: priority,
  now: _now,
);

void main() {
  group('validateNewThought', () {
    test('valid input passes, trimmed, with the rating', () {
      final result = _newThought(
        situation: '  At school ',
        anxiousThought: ' They will laugh  ',
        rating: 5,
      );

      expect(result.isValid, isTrue);
      expect(result.data!.situation, 'At school');
      expect(result.data!.anxiousThought, 'They will laugh');
      expect(result.data!.rating, 5);
    });

    // TC-002
    test('an empty situation fails on the situation', () {
      final result = _newThought(situation: '');

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.situation]);
      expect(result.errors[ThoughtField.situation], situationRequiredMessage);
    });

    // TC-003
    test('an empty anxious thought fails on the anxious thought', () {
      final result = _newThought(anxiousThought: '');

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.anxiousThought]);
      expect(
        result.errors[ThoughtField.anxiousThought],
        anxiousThoughtRequiredMessage,
      );
    });

    // TC-005
    test('spaces only counts as empty', () {
      final result = _newThought(situation: '   ', anxiousThought: ' \n\t ');

      expect(result.errors.keys, {
        ThoughtField.situation,
        ThoughtField.anxiousThought,
      });
    });

    // TC-016
    test('a rating that is not chosen fails on the rating only', () {
      final result = _newThought(rating: null);

      expect(result.isValid, isFalse);
      expect(result.data, isNull);
      expect(result.errors.keys, [ThoughtField.rating]);
      expect(result.errors[ThoughtField.rating], ratingRequiredMessage);
    });

    // TC-016
    test('a missing rating is reported together with missing text', () {
      final result = _newThought(situation: '', rating: null);

      expect(result.errors.keys, {ThoughtField.situation, ThoughtField.rating});
    });

    test('a chosen rating from 0 to 10 passes, anything else fails', () {
      for (final rating in [0, 5, 10]) {
        final result = _newThought(rating: rating);
        expect(result.isValid, isTrue, reason: 'rating $rating');
        expect(result.data!.rating, rating);
      }
      for (final rating in [-1, 11]) {
        final result = _newThought(rating: rating);
        expect(result.isValid, isFalse, reason: 'rating $rating');
        expect(result.errors[ThoughtField.rating], ratingInvalidMessage);
      }
    });

    // TC-026
    test('a moment in the past passes and is kept as it was', () {
      final result = _newThought(happenedAt: _past);

      expect(result.isValid, isTrue);
      expect(result.data!.happenedAt, _past);
    });

    // TC-027
    test('the current moment passes, a later one fails on its field only', () {
      expect(_newThought(happenedAt: _now).isValid, isTrue);

      final result = _newThought(happenedAt: _now + 1);

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.happenedAt]);
      expect(result.errors[ThoughtField.happenedAt], happenedAtFutureMessage);
    });

    // TC-027
    test('a future moment is reported together with other errors', () {
      final result = _newThought(
        situation: '',
        happenedAt: _now + 1,
        rating: null,
      );

      expect(result.errors.keys, {
        ThoughtField.situation,
        ThoughtField.happenedAt,
        ThoughtField.rating,
      });
    });
  });

  group('validateThoughtText', () {
    test('valid text passes, trimmed', () {
      final result = _text(situation: ' s ', anxiousThought: ' t ');

      expect(result.isValid, isTrue);
      expect(result.data!.situation, 's');
      expect(result.data!.anxiousThought, 't');
    });

    // TC-009
    test('clearing a field fails on that field', () {
      final result = _text(situation: 'kept', anxiousThought: '  ');

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.anxiousThought]);
    });

    // TC-029
    test('a changed moment in the past is kept as it was', () {
      final result = _text(happenedAt: 7000);

      expect(result.isValid, isTrue);
      expect(result.data!.happenedAt, 7000);
    });

    // TC-027
    test('a later moment fails on its field when editing too', () {
      final result = _text(happenedAt: _now + 1);

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.happenedAt]);
      expect(result.errors[ThoughtField.happenedAt], happenedAtFutureMessage);
    });
  });

  group('priority', () {
    // TC-038
    test('a priority that is not chosen fails on the priority only', () {
      final result = _newThought(priority: null);

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.priority]);
      expect(result.errors[ThoughtField.priority], priorityRequiredMessage);
    });

    // TC-043
    test('an edit without a priority fails on the priority only', () {
      final result = _text(priority: null);

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.priority]);
    });

    test('a chosen priority passes for capture and for edit', () {
      for (final priority in ThoughtPriority.values) {
        expect(_newThought(priority: priority).data!.priority, priority);
        expect(_text(priority: priority).data!.priority, priority);
      }
    });
  });
}

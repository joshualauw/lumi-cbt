import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/logic/thought_input.dart';

void main() {
  group('validateNewThought', () {
    test('valid input passes, trimmed, with the rating', () {
      final result = validateNewThought(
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
      final result = validateNewThought(
        situation: '',
        anxiousThought: 'thought',
        rating: 5,
      );

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.situation]);
      expect(result.errors[ThoughtField.situation], situationRequiredMessage);
    });

    // TC-003
    test('an empty anxious thought fails on the anxious thought', () {
      final result = validateNewThought(
        situation: 'situation',
        anxiousThought: '',
        rating: 5,
      );

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.anxiousThought]);
      expect(
        result.errors[ThoughtField.anxiousThought],
        anxiousThoughtRequiredMessage,
      );
    });

    // TC-005
    test('spaces only counts as empty', () {
      final result = validateNewThought(
        situation: '   ',
        anxiousThought: ' \n\t ',
        rating: 5,
      );

      expect(result.errors.keys, {
        ThoughtField.situation,
        ThoughtField.anxiousThought,
      });
    });

    // TC-016
    test('a rating that is not chosen fails on the rating only', () {
      final result = validateNewThought(
        situation: 'situation',
        anxiousThought: 'thought',
        rating: null,
      );

      expect(result.isValid, isFalse);
      expect(result.data, isNull);
      expect(result.errors.keys, [ThoughtField.rating]);
      expect(result.errors[ThoughtField.rating], ratingRequiredMessage);
    });

    // TC-016
    test('a missing rating is reported together with missing text', () {
      final result = validateNewThought(
        situation: '',
        anxiousThought: 'thought',
        rating: null,
      );

      expect(result.errors.keys, {ThoughtField.situation, ThoughtField.rating});
    });

    test('a chosen rating from 0 to 10 passes, anything else fails', () {
      for (final rating in [0, 5, 10]) {
        final result = validateNewThought(
          situation: 's',
          anxiousThought: 't',
          rating: rating,
        );
        expect(result.isValid, isTrue, reason: 'rating $rating');
        expect(result.data!.rating, rating);
      }
      for (final rating in [-1, 11]) {
        final result = validateNewThought(
          situation: 's',
          anxiousThought: 't',
          rating: rating,
        );
        expect(result.isValid, isFalse, reason: 'rating $rating');
        expect(result.errors[ThoughtField.rating], ratingInvalidMessage);
      }
    });
  });

  group('validateThoughtText', () {
    test('valid text passes, trimmed', () {
      final result = validateThoughtText(
        situation: ' s ',
        anxiousThought: ' t ',
      );

      expect(result.isValid, isTrue);
      expect(result.data!.situation, 's');
      expect(result.data!.anxiousThought, 't');
    });

    // TC-009
    test('clearing a field fails on that field', () {
      final result = validateThoughtText(
        situation: 'kept',
        anxiousThought: '  ',
      );

      expect(result.isValid, isFalse);
      expect(result.errors.keys, [ThoughtField.anxiousThought]);
    });
  });
}

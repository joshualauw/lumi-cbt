import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/logic/belief_band.dart';

void main() {
  // TD-020
  test('0 to 3 is low', () {
    for (final rating in [0, 1, 2, 3]) {
      expect(beliefBandOf(rating), BeliefBand.low, reason: '$rating');
    }
  });

  // TD-021
  test('4 to 6 is medium', () {
    for (final rating in [4, 5, 6]) {
      expect(beliefBandOf(rating), BeliefBand.medium, reason: '$rating');
    }
  });

  // TD-022
  test('7 to 10 is high, and 10 is high', () {
    for (final rating in [7, 8, 9, 10]) {
      expect(beliefBandOf(rating), BeliefBand.high, reason: '$rating');
    }
  });

  test('the edges fall on the right side', () {
    expect(beliefBandOf(3), BeliefBand.low);
    expect(beliefBandOf(4), BeliefBand.medium);
    expect(beliefBandOf(6), BeliefBand.medium);
    expect(beliefBandOf(7), BeliefBand.high);
  });

  test('every rating from 0 to 10 has a band', () {
    final bands = [for (var r = 0; r <= 10; r++) beliefBandOf(r)];

    expect(bands.where((b) => b == BeliefBand.low), hasLength(4));
    expect(bands.where((b) => b == BeliefBand.medium), hasLength(3));
    expect(bands.where((b) => b == BeliefBand.high), hasLength(4));
  });

  test('a value outside 0 to 10 falls into the nearest band', () {
    expect(beliefBandOf(-1), BeliefBand.low);
    expect(beliefBandOf(11), BeliefBand.high);
  });
}

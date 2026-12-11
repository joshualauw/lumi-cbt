import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/logic/belief_band.dart';

void main() {
  // TD-020
  test('1 to 4 (and legacy 0) is low (Comfortable)', () {
    for (final rating in [0, 1, 2, 3, 4]) {
      expect(beliefBandOf(rating), BeliefBand.low, reason: '$rating');
    }
    expect(BeliefBand.low.label, 'Comfortable');
  });

  // TD-021
  test('5 to 7 is medium (Manageable)', () {
    for (final rating in [5, 6, 7]) {
      expect(beliefBandOf(rating), BeliefBand.medium, reason: '$rating');
    }
    expect(BeliefBand.medium.label, 'Manageable');
  });

  // TD-022
  test('8 to 10 is high (Unapproachable)', () {
    for (final rating in [8, 9, 10]) {
      expect(beliefBandOf(rating), BeliefBand.high, reason: '$rating');
    }
    expect(BeliefBand.high.label, 'Unapproachable');
  });

  test('the edges fall on the right side', () {
    expect(beliefBandOf(4), BeliefBand.low);
    expect(beliefBandOf(5), BeliefBand.medium);
    expect(beliefBandOf(7), BeliefBand.medium);
    expect(beliefBandOf(8), BeliefBand.high);
  });

  test('every rating from 1 to 10 has a band', () {
    final bands = [for (var r = 1; r <= 10; r++) beliefBandOf(r)];

    expect(bands.where((b) => b == BeliefBand.low), hasLength(4));
    expect(bands.where((b) => b == BeliefBand.medium), hasLength(3));
    expect(bands.where((b) => b == BeliefBand.high), hasLength(3));
  });

  test('a value outside 1 to 10 falls into the nearest band', () {
    expect(beliefBandOf(-1), BeliefBand.low);
    expect(beliefBandOf(11), BeliefBand.high);
  });
}

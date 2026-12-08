import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/logic/rating_chain.dart';

void main() {
  // TL-027
  test('one rating stands alone, with no arrow', () {
    final values = collapsedRatings(first: 8, latest: 8, count: 1);

    expect(formatRatingChain(values), '8');
  });

  test('two ratings show first and latest', () {
    final values = collapsedRatings(first: 8, latest: 4, count: 2);

    expect(formatRatingChain(values), '8 → 4');
  });

  // TL-028
  test('four ratings collapse to first and latest', () {
    final values = collapsedRatings(first: 8, latest: 4, count: 4);

    expect(formatRatingChain(values), '8 → 4');
  });

  test('four ratings in full, oldest first', () {
    expect(formatRatingChain([8, 6, 10, 4]), '8 → 6 → 10 → 4');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exposures/logic/exposure_score.dart';

void main() {
  // EX-040
  test('a score is shown as n/10 and read as n out of 10', () {
    expect(exposureScoreMin, 0);
    expect(exposureScoreMax, 10);
    expect([0, 9, 10].map(formatScore), ['0/10', '9/10', '10/10']);
    expect([0, 9, 10].map(spokenScore), [
      '0 out of 10',
      '9 out of 10',
      '10 out of 10',
    ]);
  });
}

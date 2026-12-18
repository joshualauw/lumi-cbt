import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/summary/logic/exposure_bucket.dart';

void main() {
  // TS-025, TS-026
  test('ExposureBucket.fromScore classifies every score 0..10 correctly', () {
    final expected = <int, ExposureBucket>{
      0: ExposureBucket.veryRough,
      1: ExposureBucket.veryRough,
      2: ExposureBucket.veryRough,
      3: ExposureBucket.rough,
      4: ExposureBucket.rough,
      5: ExposureBucket.mixed,
      6: ExposureBucket.mixed,
      7: ExposureBucket.good,
      8: ExposureBucket.good,
      9: ExposureBucket.great,
      10: ExposureBucket.great,
    };

    for (final entry in expected.entries) {
      expect(ExposureBucket.fromScore(entry.key), entry.value);
    }

    expect(ExposureBucket.veryRough.label, 'Very rough');
    expect(ExposureBucket.veryRough.rangeHint, '0–2');
    expect(ExposureBucket.rough.label, 'Rough');
    expect(ExposureBucket.rough.rangeHint, '3–4');
    expect(ExposureBucket.mixed.label, 'Mixed');
    expect(ExposureBucket.mixed.rangeHint, '5–6');
    expect(ExposureBucket.good.label, 'Good');
    expect(ExposureBucket.good.rangeHint, '7–8');
    expect(ExposureBucket.great.label, 'Great');
    expect(ExposureBucket.great.rangeHint, '9–10');
  });
}

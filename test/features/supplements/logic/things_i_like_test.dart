import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/logic/things_i_like.dart';

void main() {
  test('the limit is ten', () {
    expect(thingsILikeMax, 10);
  });

  // TI-013, TI-014
  test('lines are trimmed and blanks dropped, in order', () {
    expect(cleanThingsILike(['  Kind ', '', '   ', 'Funny', '\n', 'Patient']), [
      'Kind',
      'Funny',
      'Patient',
    ]);
  });

  test('an all-blank list becomes empty', () {
    expect(cleanThingsILike(['', '  ']), isEmpty);
    expect(cleanThingsILike([]), isEmpty);
  });

  // TI-022
  test('the count is not capped, so restored lines are never dropped', () {
    final twelve = [for (var i = 1; i <= 12; i++) 'Line $i'];

    expect(cleanThingsILike(twelve), twelve);
  });
}

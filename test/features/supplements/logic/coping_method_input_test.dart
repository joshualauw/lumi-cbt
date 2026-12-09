import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/logic/coping_method_input.dart';

void main() {
  // CK-014
  test('an empty name gives the message', () {
    expect(copingMethodNameError(''), 'Name your coping method');
    expect(copingMethodNameError(''), copingMethodNameRequiredMessage);
  });

  // CK-015
  test('a spaces-only name counts as empty', () {
    expect(copingMethodNameError('   \n\t '), copingMethodNameRequiredMessage);
  });

  test('a real name has no error', () {
    expect(copingMethodNameError('Box breathing'), isNull);
    expect(copingMethodNameError('  a  '), isNull);
  });
}

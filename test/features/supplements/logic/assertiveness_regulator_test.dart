import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/supplements/logic/assertiveness_regulator.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';

SupplementItem _item(int id, String title, String mode) => SupplementItem(
  id: id,
  supplement: SupplementKeys.assertivenessRegulator,
  title: title,
  details: mode,
  createdAt: 1000,
  updatedAt: 1000,
);

void main() {
  test('groups items by mode in order and ignores unknown mode keys', () {
    final grouped = groupAssertivenessItems([
      _item(1, 'Large group meeting', 'passive'),
      _item(2, '1-on-1 with close friend', 'assertive'),
      _item(3, 'Interrupted mid-sentence', 'passive'),
      _item(4, 'Unknown entry', 'other'),
      _item(5, 'Tired after work', 'aggressive'),
    ]);

    expect(grouped.isEmpty, isFalse);
    expect(grouped.passive, [
      'Large group meeting',
      'Interrupted mid-sentence',
    ]);
    expect(grouped.assertive, ['1-on-1 with close friend']);
    expect(grouped.aggressive, ['Tired after work']);
  });

  test('trims outer spaces, drops blank lines, and has no item cap', () {
    final manyPassive = [for (var i = 1; i <= 12; i++) '  Passive $i  '];
    final cleaned = cleanAssertivenessEntries(
      passive: [...manyPassive, '', '   '],
      assertive: ['  ', 'Speak up cleanly'],
      aggressive: ['\t'],
    );

    expect(cleaned.length, 13);
    expect(cleaned.first, (title: 'Passive 1', details: 'passive'));
    expect(cleaned[11], (title: 'Passive 12', details: 'passive'));
    expect(cleaned.last, (title: 'Speak up cleanly', details: 'assertive'));
  });
}

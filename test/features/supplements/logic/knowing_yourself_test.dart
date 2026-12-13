import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/supplements/legacy/knowing_yourself_legacy.dart';
import 'package:lumi_cbt/features/supplements/logic/knowing_yourself.dart';

SupplementItem _item(String title, {String details = '', int id = 1}) {
  return SupplementItem(
    id: id,
    supplement: 'things_i_like',
    title: title,
    details: details,
    createdAt: 1000 + id,
    updatedAt: 1000 + id,
  );
}

void main() {
  // KY-013
  test('entries are trimmed and blanks dropped in fixed category order', () {
    final cleaned = cleanKnowingYourselfEntries(
      good: ['  Kind ', '', '   ', 'Patient'],
      neutral: [' Quiet ', '\n'],
      bad: ['  Overthinks  ', ''],
    );

    expect(cleaned, [
      (title: 'Kind', details: 'good'),
      (title: 'Patient', details: 'good'),
      (title: 'Quiet', details: 'neutral'),
      (title: 'Overthinks', details: 'bad'),
    ]);
  });

  test('all-blank lists become empty', () {
    expect(
      cleanKnowingYourselfEntries(
        good: ['', '  '],
        neutral: ['\n'],
        bad: [],
      ),
      isEmpty,
    );
  });

  // KY-010
  test('the count is not capped past ten in any category', () {
    final twelve = [for (var i = 1; i <= 12; i++) 'Line $i'];
    final cleaned = cleanKnowingYourselfEntries(
      good: twelve,
      neutral: const [],
      bad: const [],
    );

    expect(cleaned.length, 12);
  });

  // KY-006
  test('legacy items with empty or unknown details default to Good', () {
    expect(resolveKnowingYourselfCategory(''), KnowingYourselfCategory.good);
    expect(
      resolveKnowingYourselfCategory('unknown'),
      KnowingYourselfCategory.good,
    );

    final grouped = groupKnowingYourselfItems([
      _item('Legacy 1', details: '', id: 1),
      _item('Explicit good', details: 'good', id: 2),
      _item('Neutral trait', details: 'neutral', id: 3),
      _item('Bad habit', details: 'bad', id: 4),
      _item('Legacy 2', details: 'old_tag', id: 5),
    ]);

    expect(grouped.good, ['Legacy 1', 'Explicit good', 'Legacy 2']);
    expect(grouped.neutral, ['Neutral trait']);
    expect(grouped.bad, ['Bad habit']);
  });
}

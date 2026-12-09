import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';
import 'package:lumi_cbt/features/exercises/logic/picker_order.dart';

/// A thought with only the fields the order cares about.
ThoughtSummary _thought(int id) => ThoughtSummary(
  id: id,
  situation: 's$id',
  anxiousThought: 't$id',
  happenedAt: id * 1000,
  createdAt: id * 1000,
  updatedAt: id * 1000,
  currentRating: 5,
  firstRating: 5,
  ratingCount: 1,
);

List<int> _ids(List<ThoughtSummary> list) => [for (final t in list) t.id];

/// A doneness with [filled] of [total] parts filled.
Doneness _doneness(int filled, int total) => Doneness([
  for (var i = 0; i < total; i++)
    PartStatus(
      key: 'p$i',
      label: 'Part $i',
      state: i < filled ? PartState.filled : PartState.missing,
    ),
]);

final _full = _doneness(3, 3);
final _partly = _doneness(1, 3);

void main() {
  // The list as the app provides it: newest first (higher id is newer).
  final newestFirst = [_thought(4), _thought(3), _thought(2), _thought(1)];

  // ET-004
  test('thoughts without the exercise keep their newest-first order', () {
    expect(_ids(orderForPicker(newestFirst, {})), [4, 3, 2, 1]);
  });

  // ET-005
  test('a newer fully done thought goes below an older one not done', () {
    final ordered = orderForPicker(newestFirst, {4: _full});

    expect(_ids(ordered), [3, 2, 1, 4]);
  });

  // ET-006
  test('fully done thoughts keep newest first, below every other', () {
    final ordered = orderForPicker(newestFirst, {4: _full, 2: _full});

    expect(_ids(ordered), [3, 1, 4, 2]);
  });

  // ET-022
  test('a partly done thought stays above a fully done one', () {
    final ordered = orderForPicker(newestFirst, {4: _full, 1: _partly});

    expect(_ids(ordered), [3, 2, 1, 4]);
  });

  // ET-007
  test('a thought moves down once its last part is filled', () {
    expect(_ids(orderForPicker(newestFirst, {4: _partly})), [4, 3, 2, 1]);
    expect(_ids(orderForPicker(newestFirst, {4: _full})), [3, 2, 1, 4]);
  });

  test('an empty list and an all-done list work', () {
    expect(orderForPicker(const [], {1: _full}), isEmpty);
    expect(
      _ids(
        orderForPicker(newestFirst, {
          for (final id in [1, 2, 3, 4]) id: _full,
        }),
      ),
      [4, 3, 2, 1],
    );
  });

  test('ids that match no thought are ignored', () {
    expect(_ids(orderForPicker(newestFirst, {99: _full})), [4, 3, 2, 1]);
  });
}

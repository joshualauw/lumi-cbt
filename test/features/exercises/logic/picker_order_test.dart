import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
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

void main() {
  // The list as the app provides it: newest first (higher id is newer).
  final newestFirst = [_thought(4), _thought(3), _thought(2), _thought(1)];

  // ET-004
  test('thoughts without the exercise keep their newest-first order', () {
    expect(_ids(orderForPicker(newestFirst, {})), [4, 3, 2, 1]);
  });

  // ET-005
  test('a newer done thought goes below an older one that is not done', () {
    final ordered = orderForPicker(newestFirst, {4});

    expect(_ids(ordered), [3, 2, 1, 4]);
  });

  // ET-006
  test('done thoughts keep newest first, below every thought not done', () {
    final ordered = orderForPicker(newestFirst, {4, 2});

    expect(_ids(ordered), [3, 1, 4, 2]);
  });

  test('an empty list and an all-done list work', () {
    expect(orderForPicker(const [], {1}), isEmpty);
    expect(_ids(orderForPicker(newestFirst, {1, 2, 3, 4})), [4, 3, 2, 1]);
  });

  test('ids that match no thought are ignored', () {
    expect(_ids(orderForPicker(newestFirst, {99})), [4, 3, 2, 1]);
  });
}

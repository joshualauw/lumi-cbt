import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exposures/logic/dot_window.dart';

void main() {
  group('when every dot fits', () {
    // EH-024
    test('three exposures show three dots and none is small', () {
      for (var current = 0; current < 3; current++) {
        final w = DotWindow.of(3, current);
        expect((w.start, w.count), (0, 3));
        expect(w.smallFirst, isFalse);
        expect(w.smallLast, isFalse);
      }
    });

    // EH-025
    test('seven exposures show seven dots and none is small', () {
      for (var current = 0; current < 7; current++) {
        final w = DotWindow.of(7, current);
        expect((w.start, w.count), (0, 7));
        expect(w.smallFirst || w.smallLast, isFalse, reason: '$current');
      }
    });
  });

  group('when there are more dots than fit', () {
    // EH-026
    test('eight on the newest show the seven newest, left end small', () {
      final w = DotWindow.of(8, 7);

      expect((w.start, w.count, w.end), (1, 7, 8));
      expect(w.smallFirst, isTrue);
      expect(w.smallLast, isFalse);
    });

    // EH-027
    test('twelve on the sixth from the oldest centre it, both ends small', () {
      final w = DotWindow.of(12, 5);

      expect((w.start, w.count), (2, 7));
      expect(5 - w.start, 3, reason: 'the current dot is the middle of seven');
      expect(w.smallFirst, isTrue);
      expect(w.smallLast, isTrue);
    });

    // EH-028
    test('twelve on the oldest show the seven oldest, right end small', () {
      final w = DotWindow.of(12, 0);

      expect((w.start, w.count), (0, 7));
      expect(w.smallFirst, isFalse);
      expect(w.smallLast, isTrue);
    });

    test('twelve on the newest show the seven newest, left end small', () {
      final w = DotWindow.of(12, 11);

      expect((w.start, w.count, w.end), (5, 7, 12));
      expect(w.smallFirst, isTrue);
      expect(w.smallLast, isFalse);
    });

    // EH-029
    test('moving the current by one moves the window by one', () {
      final from = DotWindow.of(12, 5);
      final to = DotWindow.of(12, 4);

      expect(to.start, from.start - 1);
      expect(4 - to.start, 3, reason: 'still in the middle');
    });

    test('the current dot is always inside the window', () {
      for (final total in [8, 9, 12, 30]) {
        for (var current = 0; current < total; current++) {
          final w = DotWindow.of(total, current);
          expect(current, inInclusiveRange(w.start, w.end - 1));
          expect(w.count, 7);
          expect(w.start, greaterThanOrEqualTo(0));
          expect(w.end, lessThanOrEqualTo(total));
        }
      }
    });

    test('the current dot is never a small one', () {
      for (var current = 0; current < 12; current++) {
        final w = DotWindow.of(12, current);
        if (w.smallFirst) expect(current, isNot(w.start));
        if (w.smallLast) expect(current, isNot(w.end - 1));
      }
    });
  });
}

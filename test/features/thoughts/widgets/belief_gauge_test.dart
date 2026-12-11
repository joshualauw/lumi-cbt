import 'dart:typed_data';

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/thoughts/widgets/belief_gauge.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/belief_colors.dart';
import 'package:material_ui/material_ui.dart';

const _boundary = Key('boundary');

Future<void> _pump(WidgetTester tester, int rating) {
  return tester.pumpWidget(
    MaterialApp(
      theme: buildAppTheme(),
      home: Scaffold(
        body: Center(
          child: RepaintBoundary(
            key: _boundary,
            child: BeliefGauge(rating: rating),
          ),
        ),
      ),
    ),
  );
}

/// The color painted at [x], [y] (logical pixels from the gauge's top left).
Future<Color> _pixel(WidgetTester tester, double x, double y) async {
  final boundary =
      tester.renderObject(find.byKey(_boundary)) as RenderRepaintBoundary;
  final color = await tester.runAsync(() async {
    final image = await boundary.toImage();
    final data = (await image.toByteData())!;
    return _colorAt(data, image.width, x.round(), y.round());
  });
  return color!;
}

Color _colorAt(ByteData data, int width, int x, int y) {
  final i = (y * width + x) * 4;
  return Color.fromARGB(
    data.getUint8(i + 3),
    data.getUint8(i),
    data.getUint8(i + 1),
    data.getUint8(i + 2),
  );
}

bool _same(Color a, Color b) =>
    (a.r - b.r).abs() < 0.03 &&
    (a.g - b.g).abs() < 0.03 &&
    (a.b - b.b).abs() < 0.03;

// The ring's centerline around the gauge's midpoint.
const _center = BeliefGauge.size / 2;
const _edge = BeliefGauge.strokeWidth / 2;
const _top = Offset(_center, _edge);
const _right = Offset(BeliefGauge.size - _edge, _center);
const _bottom = Offset(_center, BeliefGauge.size - _edge);
const _left = Offset(_edge, _center);

void main() {
  final track = buildAppTheme().colorScheme.outlineVariant;

  Future<bool> isArc(WidgetTester tester, Offset p, Color arc) async =>
      _same(await _pixel(tester, p.dx, p.dy), arc);

  Future<bool> isTrack(WidgetTester tester, Offset p) async =>
      _same(await _pixel(tester, p.dx, p.dy), track);

  // TD-036
  testWidgets('a rating of 5 fills the right half, from the top clockwise', (
    tester,
  ) async {
    await _pump(tester, 5);

    expect(await isArc(tester, _top, beliefMediumRingColor), isTrue);
    expect(await isArc(tester, _right, beliefMediumRingColor), isTrue);
    expect(await isArc(tester, _bottom, beliefMediumRingColor), isTrue);
    expect(await isTrack(tester, _left), isTrue);
  });

  // TD-037
  testWidgets('a rating of 10 fills the whole ring', (tester) async {
    await _pump(tester, 10);

    for (final p in [_top, _right, _bottom, _left]) {
      expect(await isArc(tester, p, beliefHighRingColor), isTrue, reason: '$p');
    }
  });

  // TD-038
  testWidgets('a rating of 0 draws only the track', (tester) async {
    await _pump(tester, 0);

    for (final p in [_top, _right, _bottom, _left]) {
      expect(await isTrack(tester, p), isTrue, reason: '$p');
    }
  });

  testWidgets('a rating of 3 fills from the top to past the right, clockwise', (
    tester,
  ) async {
    await _pump(tester, 3);

    expect(await isArc(tester, _top, beliefLowRingColor), isTrue);
    expect(await isArc(tester, _right, beliefLowRingColor), isTrue);
    expect(await isTrack(tester, _bottom), isTrue);
    expect(await isTrack(tester, _left), isTrue);
  });

  // TD-020, TD-021, TD-022
  testWidgets('the arc takes the color of its band', (tester) async {
    for (final (rating, color) in [
      (1, beliefLowRingColor),
      (4, beliefLowRingColor),
      (5, beliefMediumRingColor),
      (7, beliefMediumRingColor),
      (8, beliefHighRingColor),
      (10, beliefHighRingColor),
    ]) {
      await _pump(tester, rating);
      expect(await isArc(tester, _top, color), isTrue, reason: '$rating');
    }
  });

  // TD-023
  testWidgets('the number is dark text in the middle of the ring', (
    tester,
  ) async {
    await _pump(tester, 8);

    final text = tester.widget<Text>(find.text('8'));
    final dark = buildAppTheme().colorScheme.onSurface;
    expect(text.style?.color == null || text.style!.color == dark, isTrue);
    final center = tester.getCenter(find.byType(BeliefGauge));
    expect((tester.getCenter(find.text('8')) - center).distance, lessThan(2));
  });

  test('the painter repaints only when something changes', () {
    const a = BeliefGaugePainter(
      progress: 0.5,
      color: Colors.green,
      trackColor: Colors.grey,
      strokeWidth: 8,
    );
    const same = BeliefGaugePainter(
      progress: 0.5,
      color: Colors.green,
      trackColor: Colors.grey,
      strokeWidth: 8,
    );
    const other = BeliefGaugePainter(
      progress: 0.6,
      color: Colors.green,
      trackColor: Colors.grey,
      strokeWidth: 8,
    );

    expect(a.shouldRepaint(same), isFalse);
    expect(a.shouldRepaint(other), isTrue);
  });

  testWidgets('a two-digit rating fits inside the ring at a large text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const Scaffold(body: Center(child: BeliefGauge(rating: 10))),
      ),
    );

    expect(tester.takeException(), isNull);
    final ring = tester.getRect(find.byType(BeliefGauge));
    expect(ring.contains(tester.getRect(find.text('10')).topLeft), isTrue);
    expect(ring.contains(tester.getRect(find.text('10')).bottomRight), isTrue);
  });
}

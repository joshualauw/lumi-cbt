import 'package:flutter_test/flutter_test.dart';

/// Taps the priority box with [label] (Low, Medium or High) in a thought form.
Future<void> choosePriority(
  WidgetTester tester, [
  String label = 'Medium',
]) async {
  final box = find.bySemanticsLabel(label);
  await tester.ensureVisible(box);
  await tester.tap(box);
  await tester.pump();
}

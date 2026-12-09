import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// Any "m/n done" label, whatever its numbers.
final Finder anyDonenessLabel = find.byWidgetPredicate(
  (widget) =>
      widget is Text && RegExp(r'^\d+/\d+ done$').hasMatch(widget.data ?? ''),
);

/// The "m/n done" label with exactly these numbers.
Finder donenessLabel(int done, int total) => find.text('$done/$total done');

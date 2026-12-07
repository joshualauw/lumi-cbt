import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/app/database_gate.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:material_ui/material_ui.dart';

Widget _gate(Override override) {
  return ProviderScope(
    overrides: [override],
    child: const MaterialApp(home: DatabaseGate(child: Text('child'))),
  );
}

void main() {
  testWidgets('shows a spinner while the database opens, then the child', (
    tester,
  ) async {
    final completer = Completer<void>();
    await tester.pumpWidget(
      _gate(databaseReadyProvider.overrideWith((ref) => completer.future)),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('child'), findsNothing);

    completer.complete();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('child'), findsOneWidget);
  });

  testWidgets('shows a short message when the database cannot open', (
    tester,
  ) async {
    await tester.pumpWidget(
      _gate(
        databaseReadyProvider.overrideWith(
          (ref) async => throw Exception('boom'),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Could not open the database.'), findsOneWidget);
    expect(find.text('child'), findsNothing);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/widgets/catalog_card.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pump(WidgetTester tester, {VoidCallback? onTap}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CatalogCard(
              icon: Icons.spa,
              title: 'Coping kit',
              hint: 'Things that help when you feel anxious',
              onTap: onTap ?? () {},
            ),
          ),
        ),
      );

  // SL-002, SL-003
  testWidgets('shows an icon, the title, the hint and a chevron', (
    tester,
  ) async {
    await pump(tester);

    expect(find.byIcon(Icons.spa), findsOneWidget);
    expect(find.text('Coping kit'), findsOneWidget);
    expect(find.text('Things that help when you feel anxious'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    final avatar = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(avatar.radius, 24);
  });

  // SL-006, SL-007
  testWidgets('is one button of at least 48, read as title then hint', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pump(tester);

    final card = find.byType(CatalogCard);
    expect(tester.getSemantics(card).flagsCollection.isButton, isTrue);
    expect(tester.getSize(card).height, greaterThanOrEqualTo(48));
    expect(
      find.bySemanticsLabel(
        'Coping kit. Things that help when you feel anxious',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('tapping calls back', (tester) async {
    var taps = 0;
    await pump(tester, onTap: () => taps++);

    await tester.tap(find.byType(CatalogCard));

    expect(taps, 1);
  });
}

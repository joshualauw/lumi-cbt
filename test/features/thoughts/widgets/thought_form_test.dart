import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/thoughts/logic/thought_input.dart';
import 'package:lumi_cbt/features/thoughts/widgets/thought_form.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:lumi_cbt/theme/spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/priority_helpers.dart';

Finder _field(String label) => find.widgetWithText(TextField, label);

Future<void> _pumpCreate(
  WidgetTester tester,
  List<NewThoughtInput> saved, {
  VoidCallback? onCancel,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: ThoughtForm.create(
        onCreate: (input) async => saved.add(input),
        onCancel: onCancel ?? () {},
      ),
    ),
  );
}

Future<void> _pumpEdit(
  WidgetTester tester,
  List<ThoughtEdit> saved, {
  VoidCallback? onDelete,
  ThoughtPriority? priority = ThoughtPriority.medium,
}) {
  return tester.pumpWidget(
    MaterialApp(
      home: ThoughtForm.edit(
        initialPriority: priority,
        initial: ThoughtText(
          situation: 'Old situation',
          anxiousThought: 'Old thought',
        ),
        onEdit: (input) async => saved.add(input),
        onDelete: onDelete ?? () {},
      ),
    ),
  );
}

Future<void> _save(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Save'));
  await tester.tap(find.text('Save'));
  await tester.pump();
}

/// Chooses a rating by dragging the slider to its right end (10).
Future<void> _chooseRating(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(Slider));
  await tester.drag(find.byType(Slider), const Offset(1000, 0));
  await tester.pump();
}

void main() {
  group('create', () {
    // TC-001
    testWidgets('submits both texts and the chosen rating', (tester) async {
      final saved = <NewThoughtInput>[];
      await _pumpCreate(tester, saved);

      await tester.enterText(_field('Situation'), '  Before the exam ');
      await tester.enterText(_field('Anxious thought'), 'I will fail');
      await _chooseRating(tester);
      await choosePriority(tester);
      await _save(tester);

      expect(saved, hasLength(1));
      expect(saved.single.situation, 'Before the exam');
      expect(saved.single.anxiousThought, 'I will fail');
      expect(saved.single.rating, 10);
    });

    // TC-046
    testWidgets('the capture form has no date or time field', (tester) async {
      await _pumpCreate(tester, []);

      expect(find.text('When it happened'), findsNothing);
      expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
      expect(find.byType(TextField), findsNWidgets(2));
    });

    // TC-016
    testWidgets('saving without a chosen rating shows an error', (
      tester,
    ) async {
      final saved = <NewThoughtInput>[];
      await _pumpCreate(tester, saved);

      await tester.enterText(_field('Situation'), 'Before the exam');
      await tester.enterText(_field('Anxious thought'), 'I will fail');
      await _save(tester);

      expect(find.text(ratingRequiredMessage), findsOneWidget);
      expect(find.text(situationRequiredMessage), findsNothing);
      expect(find.text(anxiousThoughtRequiredMessage), findsNothing);
      expect(saved, isEmpty);

      // Choosing a rating clears the error, and the next save goes through.
      await _chooseRating(tester);
      await choosePriority(tester);
      expect(find.text(ratingRequiredMessage), findsNothing);
      await _save(tester);
      expect(saved, hasLength(1));
      expect(saved.single.rating, 10);
    });

    // TC-002
    testWidgets('an empty situation shows its error and submits nothing', (
      tester,
    ) async {
      final saved = <NewThoughtInput>[];
      await _pumpCreate(tester, saved);

      await tester.enterText(_field('Anxious thought'), 'I will fail');
      await _chooseRating(tester);
      await choosePriority(tester);
      await _save(tester);

      expect(find.text(situationRequiredMessage), findsOneWidget);
      expect(find.text(anxiousThoughtRequiredMessage), findsNothing);
      expect(saved, isEmpty);
    });

    // TC-003
    testWidgets(
      'an empty anxious thought shows its error and submits nothing',
      (tester) async {
        final saved = <NewThoughtInput>[];
        await _pumpCreate(tester, saved);

        await tester.enterText(_field('Situation'), 'Before the exam');
        await _chooseRating(tester);
        await choosePriority(tester);
        await _save(tester);

        expect(find.text(anxiousThoughtRequiredMessage), findsOneWidget);
        expect(find.text(situationRequiredMessage), findsNothing);
        expect(saved, isEmpty);
      },
    );

    // TC-005
    testWidgets('spaces only counts as empty', (tester) async {
      final saved = <NewThoughtInput>[];
      await _pumpCreate(tester, saved);

      await tester.enterText(_field('Situation'), '    ');
      await tester.enterText(_field('Anxious thought'), '   ');
      await _chooseRating(tester);
      await choosePriority(tester);
      await _save(tester);

      expect(find.text(situationRequiredMessage), findsOneWidget);
      expect(find.text(anxiousThoughtRequiredMessage), findsOneWidget);
      expect(saved, isEmpty);
    });

    testWidgets('the errors go away after a valid save', (tester) async {
      final saved = <NewThoughtInput>[];
      await _pumpCreate(tester, saved);

      await _save(tester);
      expect(find.text(situationRequiredMessage), findsOneWidget);
      expect(find.text(ratingRequiredMessage), findsOneWidget);

      await tester.enterText(_field('Situation'), 's');
      await tester.enterText(_field('Anxious thought'), 't');
      await _chooseRating(tester);
      await choosePriority(tester);
      await _save(tester);

      expect(find.text(situationRequiredMessage), findsNothing);
      expect(find.text(ratingRequiredMessage), findsNothing);
      expect(saved, hasLength(1));
    });

    testWidgets('Cancel calls onCancel and saves nothing', (tester) async {
      final saved = <NewThoughtInput>[];
      var cancelled = false;
      await _pumpCreate(tester, saved, onCancel: () => cancelled = true);

      await tester.enterText(_field('Situation'), 'draft');
      await tester.tap(find.text('Cancel'));
      await tester.pump();

      expect(cancelled, isTrue);
      expect(saved, isEmpty);
    });
  });

  group('edit', () {
    // TC-010
    testWidgets('starts from the saved text and has no rating slider', (
      tester,
    ) async {
      await _pumpEdit(tester, []);

      expect(find.text('Old situation'), findsOneWidget);
      expect(find.text('Old thought'), findsOneWidget);
      expect(find.byType(Slider), findsNothing);
    });

    // TC-019
    testWidgets('Save spans the full width of the content', (tester) async {
      await _pumpEdit(tester, []);

      final save = tester.getSize(find.widgetWithText(FilledButton, 'Save'));
      final content = tester.getSize(find.byType(SingleChildScrollView));
      expect(save.width, content.width - 2 * Spacing.lg);
    });

    // TC-020
    testWidgets('the trash icon is at the top right and calls onDelete', (
      tester,
    ) async {
      var deletes = 0;
      await _pumpEdit(tester, [], onDelete: () => deletes++);

      final icon = find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(deleteIcon),
      );
      expect(icon, findsOneWidget);
      final bar = tester.getRect(find.byType(AppBar));
      expect(tester.getCenter(icon).dx, greaterThan(bar.center.dx));
      expect(find.text('Cancel'), findsNothing);

      await tester.tap(icon);
      expect(deletes, 1);
    });

    testWidgets('submits the changed text', (tester) async {
      final saved = <ThoughtEdit>[];
      await _pumpEdit(tester, saved);

      await tester.enterText(_field('Situation'), 'New situation');
      await _save(tester);

      expect(saved, hasLength(1));
      expect(saved.single.situation, 'New situation');
      expect(saved.single.anxiousThought, 'Old thought');
    });

    // TC-046
    testWidgets('the edit form has no date or time field', (tester) async {
      await _pumpEdit(tester, []);

      expect(find.text('When it happened'), findsNothing);
      expect(find.byIcon(Icons.calendar_today_outlined), findsNothing);
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.byType(Slider), findsNothing);
    });

    // TC-009
    testWidgets('clearing a field shows an error and submits nothing', (
      tester,
    ) async {
      final saved = <ThoughtEdit>[];
      await _pumpEdit(tester, saved);

      await tester.enterText(_field('Anxious thought'), '');
      await _save(tester);

      expect(find.text(anxiousThoughtRequiredMessage), findsOneWidget);
      expect(saved, isEmpty);
    });
  });
}

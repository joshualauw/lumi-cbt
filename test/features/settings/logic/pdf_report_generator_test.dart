import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/backup_dao.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/exercises/logic/body_feelings_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';
import 'package:lumi_cbt/features/settings/logic/pdf_report_generator.dart';
import 'package:lumi_cbt/features/settings/logic/pdf_report_model.dart';
import 'package:lumi_cbt/features/supplements/logic/people_around_me.dart';
import 'package:lumi_cbt/features/supplements/logic/positive_goals.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';
import 'package:pdf/widgets.dart' as pw;

Future<PdfFontSet> _loadTestFonts() async {
  pw.Font readFont(String path) =>
      pw.Font.ttf(ByteData.sublistView(File(path).readAsBytesSync()));
  return PdfFontSet(
    regular: readFont('assets/fonts/Roboto-Regular.ttf'),
    bold: readFont('assets/fonts/Roboto-Bold.ttf'),
    italic: readFont('assets/fonts/Roboto-Italic.ttf'),
  );
}

int _ms(int year, int month, int day) =>
    DateTime(year, month, day, 12).millisecondsSinceEpoch;

void main() {
  group('generatePdfReport', () {
    test('produces valid PDF for empty database (PE-009, PE-023)', () async {
      final model = buildPdfReportModel(
        const DatabaseSnapshot(
          thoughts: [],
          beliefRatings: [],
          exerciseRecords: [],
        ),
        exportedAt: DateTime(2026, 12, 14),
      );

      final bytes = await generatePdfReport(model, loadFonts: _loadTestFonts);
      expect(bytes.length, greaterThan(500));
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });

    test('produces valid PDF for full All time dataset with Unicode and emojis '
        '(PE-011, PE-019)', () async {
      final snapshot = DatabaseSnapshot(
        thoughts: [
          Thought(
            id: 1,
            situation: 'Team presentation — Q4 review',
            anxiousThought: 'I’ll freeze up and forget everything 😅',
            priority: ThoughtPriority.high,
            createdAt: _ms(2026, 11, 1),
            updatedAt: _ms(2026, 12, 4),
          ),
        ],
        beliefRatings: [
          BeliefRating(id: 1, thoughtId: 1, value: 8, createdAt: _ms(2026, 11, 1)),
          BeliefRating(id: 2, thoughtId: 1, value: 4, createdAt: _ms(2026, 12, 4)),
        ],
        exerciseRecords: [
          ExerciseRecord(
            id: 1,
            thoughtId: 1,
            exercise: ExerciseKeys.controlCheck,
            answers: const ControlCheckAnswers(
              control: ControlLevel.partly,
              reason: 'I can prepare.',
              letGo: 'Accept nervousness.',
            ).toJson(),
            createdAt: _ms(2026, 11, 2),
            updatedAt: _ms(2026, 11, 2),
          ),
          ExerciseRecord(
            id: 2,
            thoughtId: 1,
            exercise: ExerciseKeys.bodyFeelings,
            answers: const BodyFeelingsAnswers(
              places: [PlaceText(BodyPlace.chest, 'Tight')],
              strength: BodyStrength.medium,
            ).toJson(),
            createdAt: _ms(2026, 11, 2),
            updatedAt: _ms(2026, 11, 2),
          ),
          ExerciseRecord(
            id: 3,
            thoughtId: 1,
            exercise: ExerciseKeys.detective,
            answers: const DetectiveAnswers(
              trueClues: ['Nervous last time'],
              disproveClues: ['Good feedback'],
              statement: 'I know the material.',
            ).toJson(),
            createdAt: _ms(2026, 11, 3),
            updatedAt: _ms(2026, 11, 3),
          ),
          ExerciseRecord(
            id: 4,
            thoughtId: 1,
            exercise: ExerciseKeys.predictOutcome,
            answers: const PredictOutcomeAnswers(
              worst: 'Freeze',
              best: 'Great talk',
              likely: 'A little nervous then fine',
            ).toJson(),
            createdAt: _ms(2026, 11, 4),
            updatedAt: _ms(2026, 11, 4),
          ),
          ExerciseRecord(
            id: 5,
            thoughtId: 1,
            exercise: ExerciseKeys.braceYourself,
            answers: const BraceYourselfAnswers(
              action: 'Bring bullet notes',
              solutions: [
                BraceSolution(
                  solution: 'Rehearse once',
                  pros: 'Calmer',
                  cons: 'Takes 20 min',
                ),
              ],
            ).toJson(),
            createdAt: _ms(2026, 11, 5),
            updatedAt: _ms(2026, 11, 5),
          ),
        ],
        exposures: [
          Exposure(
            id: 1,
            thoughtId: 1,
            day: '2026-12-04',
            score: 8,
            note: 'Went smoothly!',
            createdAt: _ms(2026, 12, 4),
            updatedAt: _ms(2026, 12, 4),
          ),
        ],
        exposureComparisons: [
          ExposureComparison(
            id: 1,
            exposureId: 1,
            exercise: ExerciseKeys.detective,
            body: 'My realistic thought held up.',
            createdAt: _ms(2026, 12, 4),
            updatedAt: _ms(2026, 12, 4),
          ),
        ],
        diaryEntries: [
          for (var i = 0; i < Mood.values.length; i++)
            DiaryEntry(
              id: i + 1,
              day: '2026-12-0${i + 1}',
              mood: Mood.values[i].value,
              body: 'Day ${i + 1} note with emoji 🙂',
              createdAt: _ms(2026, 12, i + 1),
              updatedAt: _ms(2026, 12, i + 1),
            ),
        ],
        dailyBasics: [
          DailyBasicsLog(
            id: 1,
            day: '2026-12-04',
            sleepHours: 7.5,
            sleepNote: 'Restful',
            movement: 'active',
            movementNote: 'Walk',
            eating: 'good',
            eatingNote: '',
            createdAt: _ms(2026, 12, 4),
            updatedAt: _ms(2026, 12, 4),
          ),
        ],
        supplementItems: [
          SupplementItem(
            id: 1,
            supplement: SupplementKeys.copingKit,
            title: 'Box breathing',
            details: '4-4-4-4',
            createdAt: _ms(2026, 11, 1),
            updatedAt: _ms(2026, 11, 1),
          ),
          SupplementItem(
            id: 2,
            supplement: SupplementKeys.knowingYourself,
            title: 'Reliable',
            details: 'good',
            createdAt: _ms(2026, 11, 1),
            updatedAt: _ms(2026, 11, 1),
          ),
          SupplementItem(
            id: 3,
            supplement: SupplementKeys.peopleAroundMe,
            title: 'Alex',
            details: const PersonDetails(
              group: PersonGroup.friends,
              comfort: 5,
            ).toJsonString(),
            createdAt: _ms(2026, 11, 1),
            updatedAt: _ms(2026, 11, 1),
          ),
          SupplementItem(
            id: 4,
            supplement: SupplementKeys.assertivenessRegulator,
            title: 'Asking for deadlines',
            details: 'assertive',
            createdAt: _ms(2026, 11, 1),
            updatedAt: _ms(2026, 11, 1),
          ),
          SupplementItem(
            id: 5,
            supplement: SupplementKeys.positiveGoals,
            title: 'Walk 3x/week',
            details: const PositiveGoalDetails(
              scope: GoalScope.monthly,
              period: '2026-11',
              done: true,
            ).toJsonString(),
            createdAt: _ms(2026, 11, 1),
            updatedAt: _ms(2026, 11, 1),
          ),
        ],
      );

      final model = buildPdfReportModel(
        snapshot,
        range: PdfDateRange(
          start: DateTime(2026, 11, 1),
          end: DateTime(2026, 12, 14),
        ),
        exportedAt: DateTime(2026, 12, 14),
      );

      final bytes = await generatePdfReport(model, loadFonts: _loadTestFonts);
      expect(bytes.length, greaterThan(1500));
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });
}

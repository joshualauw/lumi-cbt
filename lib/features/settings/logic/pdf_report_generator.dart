import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../db/app_database.dart';
import '../../../db/tables/thoughts.dart';
import '../../diary/logic/mood.dart';
import '../../supplements/logic/people_around_me.dart';
import 'pdf_report_model.dart';

/// Font set injected into [generatePdfReport].
class PdfFontSet {
  const PdfFontSet({
    required this.regular,
    required this.bold,
    required this.italic,
  });

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font italic;
}

typedef PdfFontLoader = Future<PdfFontSet> Function();

/// Loads bundled Roboto TTF fonts from `assets/fonts/` for offline PDF output.
Future<PdfFontSet> loadBundledPdfFonts() async {
  final regular = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Regular.ttf'),
  );
  final bold = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Bold.ttf'),
  );
  final italic = pw.Font.ttf(
    await rootBundle.load('assets/fonts/Roboto-Italic.ttf'),
  );
  return PdfFontSet(regular: regular, bold: bold, italic: italic);
}

const _paper = PdfColor.fromInt(0xFFFFFFFF);
const _ink = PdfColor.fromInt(0xFF1A1C1A);
const _muted = PdfColor.fromInt(0xFF5A635B);
const _accent = PdfColor.fromInt(0xFF3F6148);
const _tint = PdfColor.fromInt(0xFFF1F5F1);
const _border = PdfColor.fromInt(0xFFD5DDD5);
const _warn = PdfColor.fromInt(0xFFC26D2D);
const _high = PdfColor.fromInt(0xFFB33A3A);
const _highBg = PdfColor.fromInt(0xFFF9EAEA);
const _warnBg = PdfColor.fromInt(0xFFFBF1E7);
const _goodBg = PdfColor.fromInt(0xFFEAF2EC);

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

/// Generates a readable, multi-page A4 PDF report matching the Lumi layout.
Future<Uint8List> generatePdfReport(
  PdfReportModel model, {
  PdfFontLoader loadFonts = loadBundledPdfFonts,
}) async {
  final fonts = await loadFonts();
  final doc = pw.Document(
    title: 'Lumi CBT Progress Report',
    author: 'Lumi CBT',
    theme: pw.ThemeData.withFont(
      base: fonts.regular,
      bold: fonts.bold,
      italic: fonts.italic,
    ),
  );

  // Page 1: Combined Overview.
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 28),
      footer: _footer,
      build: (context) => [
        _headerBanner(model),
        pw.SizedBox(height: 18),
        _thoughtsOverviewSection(model.thoughtsOverview),
        pw.SizedBox(height: 18),
        _diaryOverviewSection(model.diaryOverview),
      ],
    ),
  );

  // Thoughts, Diary, and Supplements sections.
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 28),
      footer: _footer,
      build: (context) => [
        _sectionHeader(
          'THOUGHTS',
          model.range == null
              ? 'All thoughts'
              : 'All thoughts • changes in range',
        ),
        pw.SizedBox(height: 10),
        if (model.thoughts.isEmpty)
          _emptyNote('No thoughts recorded yet.')
        else
          for (final thought in model.thoughts) ...[
            _thoughtCard(thought),
            pw.SizedBox(height: 10),
          ],
        pw.SizedBox(height: 14),
        _sectionHeader('DIARY', _rangeLabel(model.range)),
        pw.SizedBox(height: 10),
        if (model.diaryDays.isEmpty)
          _emptyNote('No diary entries recorded in this range.')
        else
          for (final day in model.diaryDays) ...[
            _diaryDayCard(day),
            pw.SizedBox(height: 8),
          ],
        pw.SizedBox(height: 14),
        _sectionHeader('SUPPLEMENTS', 'Current records (all)'),
        pw.SizedBox(height: 10),
        ..._supplementsWidgets(model.supplements),
      ],
    ),
  );

  return doc.save();
}

pw.Widget _footer(pw.Context context) {
  return pw.Column(
    children: [
      pw.Container(height: 0.75, color: _border),
      pw.SizedBox(height: 6),
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            'Lumi CBT Report  •  Unencrypted personal document',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
          pw.Text(
            'Page ${context.pageNumber} of ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ],
      ),
    ],
  );
}

pw.Widget _headerBanner(PdfReportModel model) {
  final rangeText = _rangeLabel(model.range);
  final exportedText = _formatDate(model.exportedAt);
  return pw.Row(
    crossAxisAlignment: pw.CrossAxisAlignment.center,
    children: [
      pw.Container(
        width: 28,
        height: 28,
        decoration: const pw.BoxDecoration(
          color: _accent,
          borderRadius: pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        alignment: pw.Alignment.center,
        child: pw.Text(
          'L',
          style: pw.TextStyle(
            color: _paper,
            fontWeight: pw.FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      pw.SizedBox(width: 10),
      pw.Expanded(
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Lumi CBT — Progress Report',
              style: pw.TextStyle(
                fontSize: 18,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Range: $rangeText   •   Exported $exportedText',
              style: const pw.TextStyle(fontSize: 9, color: _muted),
            ),
          ],
        ),
      ),
    ],
  );
}

pw.Widget _sectionHeader(String title, [String? trailing]) {
  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            title,
            style: pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: _accent,
              letterSpacing: 0.4,
            ),
          ),
          if (trailing != null)
            pw.Text(
              trailing,
              style: const pw.TextStyle(fontSize: 9, color: _muted),
            ),
        ],
      ),
      pw.SizedBox(height: 4),
      pw.Container(height: 1.5, color: _accent),
    ],
  );
}

pw.Widget _kpiChip(String label, String value) {
  return pw.Expanded(
    child: pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: pw.BoxDecoration(
        color: _tint,
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        border: pw.Border.all(color: _border, width: 0.75),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            value,
            style: pw.TextStyle(
              fontSize: 14,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
          pw.SizedBox(height: 2),
          pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: _muted)),
        ],
      ),
    ),
  );
}

pw.Widget _thoughtsOverviewSection(PdfThoughtsOverview o) {
  final expValue = o.avgExposureScore == null
      ? '${o.exposuresCount}'
      : '${o.exposuresCount} (${o.avgExposureScore!.toStringAsFixed(1)}/10)';
  final maxBand = [
    o.unapproachableCount,
    o.manageableCount,
    o.comfortableCount,
  ].reduce(math.max);

  String shiftText() {
    if (o.avgBeliefStart == null || o.avgBeliefLatest == null) {
      return 'No rescored thoughts in range';
    }
    final delta = o.avgBeliefDelta!;
    final sign = delta > 0 ? '+' : '';
    return '${o.avgBeliefStart!.toStringAsFixed(1)}  ->  '
        '${o.avgBeliefLatest!.toStringAsFixed(1)}  ($sign${delta.toStringAsFixed(1)})';
  }

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      _sectionHeader(
        'THOUGHTS SUMMARY',
        '${o.totalThoughts} ${o.totalThoughts == 1 ? 'thought' : 'thoughts'}',
      ),
      pw.SizedBox(height: 8),
      pw.Row(
        children: [
          _kpiChip('Thoughts', '${o.totalThoughts}'),
          pw.SizedBox(width: 8),
          _kpiChip('Rescored', '${o.rescoredCount}'),
          pw.SizedBox(width: 8),
          _kpiChip('Exercises', '${o.attemptedExercisesCount}'),
          pw.SizedBox(width: 8),
          _kpiChip('Exposures (avg)', expValue),
        ],
      ),
      pw.SizedBox(height: 8),
      pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _border, width: 0.75),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Belief shift (${o.rescoredCount} rescored)',
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _ink,
                  ),
                ),
                pw.Text(
                  shiftText(),
                  style: pw.TextStyle(
                    fontSize: 9.5,
                    fontWeight: pw.FontWeight.bold,
                    color: _accent,
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            _bandBar('Unapproachable (8–10)', o.unapproachableCount, maxBand, _high),
            pw.SizedBox(height: 4),
            _bandBar('Manageable (5–7)', o.manageableCount, maxBand, _warn),
            pw.SizedBox(height: 4),
            _bandBar('Comfortable (1–4)', o.comfortableCount, maxBand, _accent),
          ],
        ),
      ),
    ],
  );
}

pw.Widget _bandBar(String label, int count, int maxCount, PdfColor color) {
  final flexFilled = maxCount == 0 ? 0 : ((count / maxCount) * 100).round();
  final flexEmpty = 100 - flexFilled;
  return pw.Row(
    children: [
      pw.SizedBox(
        width: 125,
        child: pw.Text(
          label,
          style: const pw.TextStyle(fontSize: 9, color: _ink),
        ),
      ),
      pw.Expanded(
        child: pw.Container(
          height: 8,
          decoration: const pw.BoxDecoration(
            color: _tint,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: flexFilled == 0
              ? pw.SizedBox()
              : pw.Row(
                  children: [
                    pw.Expanded(
                      flex: flexFilled,
                      child: pw.Container(
                        decoration: pw.BoxDecoration(
                          color: color,
                          borderRadius: const pw.BorderRadius.all(
                            pw.Radius.circular(4),
                          ),
                        ),
                      ),
                    ),
                    if (flexEmpty > 0) pw.Expanded(flex: flexEmpty, child: pw.SizedBox()),
                  ],
                ),
        ),
      ),
      pw.SizedBox(width: 10),
      pw.SizedBox(
        width: 22,
        child: pw.Text(
          '$count',
          textAlign: pw.TextAlign.right,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
      ),
    ],
  );
}

pw.Widget _diaryOverviewSection(PdfDiaryOverview o) {
  final sleepText = o.avgSleepHours == null
      ? '—'
      : '${o.avgSleepHours!.toStringAsFixed(1)} h';

  final basicsParts = <String>[
    if (o.avgSleepHours != null)
      'Sleep: ${o.minSleepHours!.toStringAsFixed(1)}–'
          '${o.maxSleepHours!.toStringAsFixed(1)} h '
          '(avg ${o.avgSleepHours!.toStringAsFixed(1)} h)',
    'Movement: ${o.activeMovementCount} Active, '
        '${o.lightMovementCount} Light, ${o.noneMovementCount} None',
    'Eating: ${o.goodEatingCount} Good, '
        '${o.okayEatingCount} Okay, ${o.badEatingCount} Bad',
  ];

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      _sectionHeader(
        'DIARY SUMMARY',
        '${o.moodDaysCount} ${o.moodDaysCount == 1 ? 'day' : 'days'} logged',
      ),
      pw.SizedBox(height: 8),
      pw.Row(
        children: [
          _kpiChip('Mood days', '${o.moodDaysCount}'),
          pw.SizedBox(width: 8),
          _kpiChip('Daily basics', '${o.dailyBasicsDaysCount}'),
          pw.SizedBox(width: 8),
          _kpiChip('Avg sleep', sleepText),
        ],
      ),
      pw.SizedBox(height: 8),
      pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _border, width: 0.75),
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Text(
              'Mood distribution',
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                for (final mood in Mood.values.reversed)
                  _moodPill(mood, o.moodCounts[mood] ?? 0),
              ],
            ),
            if (o.moodTrend.isNotEmpty) ...[
              pw.SizedBox(height: 10),
              pw.Text(
                'Mood over time',
                style: pw.TextStyle(
                  fontSize: 9.5,
                  fontWeight: pw.FontWeight.bold,
                  color: _ink,
                ),
              ),
              pw.SizedBox(height: 6),
              _moodTrendChart(o.moodTrend),
            ],
            pw.SizedBox(height: 10),
            pw.Container(height: 0.75, color: _border),
            pw.SizedBox(height: 6),
            pw.Text(
              'Daily basics  •  ${basicsParts.join('  •  ')}',
              style: const pw.TextStyle(fontSize: 8.5, color: _muted),
            ),
          ],
        ),
      ),
    ],
  );
}

pw.Widget _moodPill(Mood mood, int count) {
  return pw.Container(
    padding: const pw.EdgeInsets.symmetric(horizontal: 7, vertical: 3),
    decoration: pw.BoxDecoration(
      color: _tint,
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(12)),
      border: pw.Border.all(color: _border, width: 0.6),
    ),
    child: pw.Row(
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        _vectorMoodFace(mood, size: 12),
        pw.SizedBox(width: 4),
        pw.Text(
          '${mood.label}: $count',
          style: const pw.TextStyle(fontSize: 8.5, color: _ink),
        ),
      ],
    ),
  );
}

pw.Widget _moodTrendChart(List<PdfMoodPoint> points) {
  const chartHeight = 72.0;
  final startLabel = _formatDayKey(points.first.day);
  final endLabel = _formatDayKey(points.last.day);

  return pw.Column(
    crossAxisAlignment: pw.CrossAxisAlignment.stretch,
    children: [
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.SizedBox(
            width: 34,
            height: chartHeight,
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text('Great', style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
                pw.Text('Okay', style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
                pw.Text('Awful', style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
              ],
            ),
          ),
          pw.SizedBox(width: 6),
          pw.Expanded(
            child: pw.SizedBox(
              height: chartHeight,
              child: pw.CustomPaint(
                painter: (PdfGraphics canvas, PdfPoint size) {
                  const padY = 6.0;
                  final h = size.y - padY * 2;
                  final w = size.x;

                  // Horizontal guide lines for Great (5), Okay (3), Awful (0).
                  canvas
                    ..setStrokeColor(_border)
                    ..setLineWidth(0.6);
                  for (final lvl in const [0, 3, 5]) {
                    final y = padY + h * (lvl / 5.0);
                    canvas
                      ..moveTo(0, y)
                      ..lineTo(w, y)
                      ..strokePath();
                  }

                  // Trend line and dots.
                  canvas
                    ..setStrokeColor(_accent)
                    ..setLineWidth(1.4);
                  if (points.length >= 2) {
                    for (var i = 0; i < points.length; i++) {
                      final x = w * i / (points.length - 1);
                      final y = padY + h * (points[i].mood.value / 5.0);
                      if (i == 0) {
                        canvas.moveTo(x, y);
                      } else {
                        canvas.lineTo(x, y);
                      }
                    }
                    canvas.strokePath();
                  }

                  canvas.setFillColor(_accent);
                  for (var i = 0; i < points.length; i++) {
                    final x = points.length == 1
                        ? w / 2
                        : w * i / (points.length - 1);
                    final y = padY + h * (points[i].mood.value / 5.0);
                    canvas
                      ..drawEllipse(x, y, 2.2, 2.2)
                      ..fillPath();
                  }
                },
              ),
            ),
          ),
        ],
      ),
      pw.SizedBox(height: 3),
      pw.Padding(
        padding: const pw.EdgeInsets.only(left: 40),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(startLabel, style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
            if (points.length > 1)
              pw.Text(endLabel, style: const pw.TextStyle(fontSize: 7.5, color: _muted)),
          ],
        ),
      ),
    ],
  );
}

pw.Widget _thoughtCard(PdfThoughtReport t) {
  final (priorityLabel, priorityFg, priorityBg) = switch (t.priority) {
    ThoughtPriority.high => ('High priority', _high, _highBg),
    ThoughtPriority.medium => ('Medium priority', _warn, _warnBg),
    ThoughtPriority.low => ('Low priority', _accent, _goodBg),
    null => ('No priority', _muted, _tint),
  };

  final beliefChain = t.beliefHistory.isEmpty
      ? 'No rating'
      : [
          for (var i = 0; i < t.beliefHistory.length; i++)
            '${i == 0 && t.beliefHistory[i].isBaseline ? 'Baseline ' : ''}'
                '${t.beliefHistory[i].value} (${_formatShortDate(t.beliefHistory[i].date)})',
        ].join('  ->  ');
  final bandSuffix = t.latestBand == null ? '' : '  [${t.latestBand!.label}]';

  return pw.Container(
    padding: const pw.EdgeInsets.all(10),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _border, width: 0.8),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: pw.BoxDecoration(
                color: priorityBg,
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Text(
                priorityLabel,
                style: pw.TextStyle(
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                  color: priorityFg,
                ),
              ),
            ),
            pw.Text(
              'Captured ${_formatDate(t.createdAt)}',
              style: const pw.TextStyle(fontSize: 8, color: _muted),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        if (t.situation.isNotEmpty) ...[
          pw.Text(
            _safeText(t.situation),
            style: const pw.TextStyle(fontSize: 9, color: _muted),
          ),
          pw.SizedBox(height: 2),
        ],
        pw.Text(
          '"${_safeText(t.anxiousThought)}"',
          style: pw.TextStyle(
            fontSize: 10.5,
            fontWeight: pw.FontWeight.bold,
            color: _ink,
          ),
        ),
        pw.SizedBox(height: 6),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: const pw.BoxDecoration(
            color: _tint,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
          ),
          child: pw.Text(
            'Belief: $beliefChain$bandSuffix',
            style: pw.TextStyle(
              fontSize: 8.5,
              fontWeight: pw.FontWeight.bold,
              color: _accent,
            ),
          ),
        ),
        if (t.exercises.isNotEmpty) ...[
          pw.SizedBox(height: 8),
          for (final ex in t.exercises) ...[
            pw.Text(
              '${ex.title} (${ex.done}/${ex.total})',
              style: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            pw.SizedBox(height: 2),
            if (ex.fields.isEmpty)
              pw.Padding(
                padding: const pw.EdgeInsets.only(left: 8, bottom: 4),
                child: pw.Text(
                  'Started (no answers saved yet)',
                  style: pw.TextStyle(
                    fontSize: 8.5,
                    fontStyle: pw.FontStyle.italic,
                    color: _muted,
                  ),
                ),
              )
            else
              for (final f in ex.fields)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(left: 8, bottom: 2),
                  child: pw.RichText(
                    text: pw.TextSpan(
                      style: const pw.TextStyle(fontSize: 8.5, color: _ink),
                      children: [
                        pw.TextSpan(
                          text: '${_safeText(f.label)}: ',
                          style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold,
                            color: _muted,
                          ),
                        ),
                        pw.TextSpan(text: _safeText(f.value)),
                      ],
                    ),
                  ),
                ),
            pw.SizedBox(height: 4),
          ],
        ],
        if (t.exposures.isNotEmpty) ...[
          pw.Container(height: 0.75, color: _border),
          pw.SizedBox(height: 6),
          pw.Text(
            'Exposures',
            style: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
              color: _ink,
            ),
          ),
          pw.SizedBox(height: 4),
          for (final exp in t.exposures) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(6),
              decoration: const pw.BoxDecoration(
                color: _tint,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '${_formatDayKey(exp.day)}  •  Score ${exp.score}/10',
                    style: pw.TextStyle(
                      fontSize: 8.5,
                      fontWeight: pw.FontWeight.bold,
                      color: _accent,
                    ),
                  ),
                  if (exp.note.isNotEmpty) ...[
                    pw.SizedBox(height: 2),
                    pw.Text(
                      _safeText(exp.note),
                      style: const pw.TextStyle(fontSize: 8.5, color: _ink),
                    ),
                  ],
                  for (final comp in exp.comparisons) ...[
                    pw.SizedBox(height: 2),
                    pw.Text(
                      'How it compared (${comp.exerciseTitle}): ${_safeText(comp.text)}',
                      style: pw.TextStyle(
                        fontSize: 8,
                        fontStyle: pw.FontStyle.italic,
                        color: _muted,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            pw.SizedBox(height: 4),
          ],
        ],
      ],
    ),
  );
}

pw.Widget _diaryDayCard(PdfDiaryDay d) {
  final basicsLine = _formatDailyBasics(d.dailyBasics);
  return pw.Container(
    padding: const pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _border, width: 0.75),
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              _formatDayKey(d.day),
              style: pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _ink,
              ),
            ),
            if (d.mood != null)
              pw.Row(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  _vectorMoodFace(d.mood!, size: 13),
                  pw.SizedBox(width: 4),
                  pw.Text(
                    d.mood!.label,
                    style: pw.TextStyle(
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: _accent,
                    ),
                  ),
                ],
              ),
          ],
        ),
        if (basicsLine.isNotEmpty) ...[
          pw.SizedBox(height: 3),
          pw.Text(
            _safeText(basicsLine),
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ],
        if (d.body.isNotEmpty) ...[
          pw.SizedBox(height: 4),
          pw.Text(
            _safeText(d.body),
            style: const pw.TextStyle(fontSize: 9, color: _ink),
          ),
        ],
        for (final exp in d.exposures) ...[
          pw.SizedBox(height: 3),
          pw.Text(
            'Faced: ${_safeText(exp.thoughtSummary)} — ${exp.score}/10',
            style: pw.TextStyle(
              fontSize: 8,
              fontWeight: pw.FontWeight.bold,
              color: _accent,
            ),
          ),
        ],
      ],
    ),
  );
}

List<pw.Widget> _supplementsWidgets(PdfSupplementsReport s) {
  final copingLines = s.copingKit.isEmpty
      ? 'Nothing recorded yet.'
      : [
          for (final item in s.copingKit)
            item.details.isEmpty
                ? '• ${_safeText(item.title)}'
                : '• ${_safeText(item.title)} — ${_safeText(item.details)}',
        ].join('\n');

  final ky = s.knowingYourself;
  final kyLines = ky.isEmpty
      ? 'Nothing recorded yet.'
      : [
          if (ky.good.isNotEmpty) 'Good: ${ky.good.map(_safeText).join(', ')}',
          if (ky.neutral.isNotEmpty)
            'Neutral: ${ky.neutral.map(_safeText).join(', ')}',
          if (ky.bad.isNotEmpty) 'Bad: ${ky.bad.map(_safeText).join(', ')}',
        ].join('\n');

  final peopleLines = [
    for (final group in PersonGroup.values)
      if ((s.peopleAroundMe[group] ?? const []).isNotEmpty)
        '${group.label}: ${s.peopleAroundMe[group]!.map((p) => p.notes.isEmpty ? '${_safeText(p.name)} (${p.comfort}/5)' : '${_safeText(p.name)} (${p.comfort}/5, ${_safeText(p.notes)})').join(', ')}',
  ];

  final ar = s.assertiveness;
  final arLines = ar.isEmpty
      ? 'Nothing recorded yet.'
      : [
          if (ar.passive.isNotEmpty)
            'Passive: ${ar.passive.map(_safeText).join('; ')}',
          if (ar.assertive.isNotEmpty)
            'Assertive: ${ar.assertive.map(_safeText).join('; ')}',
          if (ar.aggressive.isNotEmpty)
            'Aggressive: ${ar.aggressive.map(_safeText).join('; ')}',
        ].join('\n');

  final goalsLines = s.positiveGoals.isEmpty
      ? 'Nothing recorded yet.'
      : [
          for (final g in s.positiveGoals)
            '${g.done ? '[x]' : '[ ]'} ${_safeText(g.title)}'
                '${g.period.isEmpty ? '' : ' (${g.period})'}',
        ].join('\n');

  return [
    _supplementBox('Coping kit', copingLines),
    pw.SizedBox(height: 8),
    _supplementBox('Knowing yourself', kyLines),
    pw.SizedBox(height: 8),
    _supplementBox(
      'People around me',
      peopleLines.isEmpty ? 'Nothing recorded yet.' : peopleLines.join('\n'),
    ),
    pw.SizedBox(height: 8),
    _supplementBox('Assertiveness regulator', arLines),
    pw.SizedBox(height: 8),
    _supplementBox('Positive goals (all)', goalsLines),
  ];
}

pw.Widget _supplementBox(String title, String body) {
  return pw.Container(
    padding: const pw.EdgeInsets.all(8),
    decoration: pw.BoxDecoration(
      color: _tint,
      borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
      border: pw.Border.all(color: _border, width: 0.6),
    ),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          title,
          style: pw.TextStyle(
            fontSize: 9.5,
            fontWeight: pw.FontWeight.bold,
            color: _accent,
          ),
        ),
        pw.SizedBox(height: 3),
        pw.Text(body, style: const pw.TextStyle(fontSize: 8.5, color: _ink)),
      ],
    ),
  );
}

pw.Widget _emptyNote(String message) {
  return pw.Text(
    message,
    style: pw.TextStyle(
      fontSize: 9,
      fontStyle: pw.FontStyle.italic,
      color: _muted,
    ),
  );
}

/// Draws a crisp vector mood face (PDF coordinates have y pointing upward).
pw.Widget _vectorMoodFace(Mood mood, {required double size}) {
  return pw.SizedBox(
    width: size,
    height: size,
    child: pw.CustomPaint(
      painter: (PdfGraphics canvas, PdfPoint s) {
        final cx = s.x / 2;
        final cy = s.y / 2;
        final r = s.x / 2 - 0.8;

        canvas
          ..setStrokeColor(_accent)
          ..setLineWidth(1.0)
          ..drawEllipse(cx, cy, r, r)
          ..strokePath();

        // Eyes (above center because PDF y goes up).
        final eyeY = cy + r * 0.22;
        canvas
          ..setFillColor(_accent)
          ..drawEllipse(cx - r * 0.32, eyeY, r * 0.1, r * 0.1)
          ..fillPath()
          ..drawEllipse(cx + r * 0.32, eyeY, r * 0.1, r * 0.1)
          ..fillPath();

        // Mouth (below center).
        final mouthY = cy - r * 0.26;
        final mouthW = r * 0.46;
        canvas
          ..setStrokeColor(_accent)
          ..setLineWidth(1.0);
        switch (mood) {
          case Mood.awful:
            canvas
              ..moveTo(cx - mouthW, mouthY - r * 0.16)
              ..curveTo(
                cx - mouthW * 0.4,
                mouthY + r * 0.2,
                cx + mouthW * 0.4,
                mouthY + r * 0.2,
                cx + mouthW,
                mouthY - r * 0.16,
              )
              ..strokePath();
          case Mood.bad:
            canvas
              ..moveTo(cx - mouthW, mouthY - r * 0.08)
              ..curveTo(
                cx - mouthW * 0.4,
                mouthY + r * 0.1,
                cx + mouthW * 0.4,
                mouthY + r * 0.1,
                cx + mouthW,
                mouthY - r * 0.08,
              )
              ..strokePath();
          case Mood.meh:
            canvas
              ..moveTo(cx - mouthW * 0.85, mouthY)
              ..lineTo(cx + mouthW * 0.85, mouthY)
              ..strokePath();
          case Mood.okay:
            canvas
              ..moveTo(cx - mouthW, mouthY + r * 0.04)
              ..curveTo(
                cx - mouthW * 0.4,
                mouthY - r * 0.12,
                cx + mouthW * 0.4,
                mouthY - r * 0.12,
                cx + mouthW,
                mouthY + r * 0.04,
              )
              ..strokePath();
          case Mood.good:
          case Mood.great:
            canvas
              ..moveTo(cx - mouthW, mouthY + r * 0.1)
              ..curveTo(
                cx - mouthW * 0.4,
                mouthY - r * 0.28,
                cx + mouthW * 0.4,
                mouthY - r * 0.28,
                cx + mouthW,
                mouthY + r * 0.1,
              )
              ..strokePath();
        }
      },
    ),
  );
}

String _formatDailyBasics(DailyBasicsLog? b) {
  if (b == null) return '';
  final parts = <String>[];
  if (b.sleepHours != null) {
    final note = b.sleepNote.isEmpty ? '' : ' (${b.sleepNote})';
    parts.add('Sleep: ${b.sleepHours!.toStringAsFixed(1)} h$note');
  }
  if (b.movement != null) {
    final label = _capitalize(b.movement!);
    final note = b.movementNote.isEmpty ? '' : ' (${b.movementNote})';
    parts.add('Movement: $label$note');
  }
  if (b.eating != null) {
    final label = _capitalize(b.eating!);
    final note = b.eatingNote.isEmpty ? '' : ' (${b.eatingNote})';
    parts.add('Eating: $label$note');
  }
  return parts.join('  •  ');
}

String _rangeLabel(PdfDateRange? range) => range == null
    ? 'All time'
    : '${_formatDate(range.start)} – ${_formatDate(range.end)}';

String _formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

String _formatShortDate(DateTime d) => '${d.day} ${_months[d.month - 1]}';

String _formatDayKey(String key) {
  final parts = key.split('-');
  if (parts.length != 3) return key;
  final y = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  final d = int.tryParse(parts[2]);
  if (y == null || m == null || d == null || m < 1 || m > 12) return key;
  return '$d ${_months[m - 1]} $y';
}

String _capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Strips astral-plane characters (such as color emojis) that Roboto TTF
/// cannot render, preventing missing-glyph crashes during PDF generation.
String _safeText(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune <= 0xFFFF) {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

import 'package:material_ui/material_ui.dart';

/// Muted series colors for Summary charts and breakdown cards, chosen to stay
/// calm and reach at least 3:1 contrast against both light and dark surfaces.
const Color summaryMoodColor = Color(0xFF568C58);
const Color summarySleepColor = Color(0xFF5478B0);
const Color summaryMovementColor = Color(0xFFB86A3C);
const Color summaryEatingColor = Color(0xFF8E5EA2);

/// Five-step calm muted red-to-green ramp for Exposure buckets (`0–2` to `9–10`),
/// kept >= 3:1 against both light and dark card surfaces.
const Color summaryBeliefLowColor = Color(0xFF568C58);
const Color summaryBeliefMediumColor = Color(0xFF96853F);
const Color summaryBeliefHighColor = Color(0xFFBA6058);

const Color summaryExposureVeryRoughColor = Color(0xFFBA6058);
const Color summaryExposureRoughColor = Color(0xFFBF7D46);
const Color summaryExposureMixedColor = Color(0xFF96853F);
const Color summaryExposureGoodColor = Color(0xFF6B9150);
const Color summaryExposureGreatColor = Color(0xFF4F8C65);

/// Soft tinted fill for heatmap cells so colors stay airy on the card surface.
Color summaryHeatmapCellFill(Color bucketColor, Color cardSurface) =>
    Color.alphaBlend(bucketColor.withValues(alpha: 0.28), cardSurface);

/// Cell text colors chosen per fill luminance so numbers keep >= 4.5:1
/// contrast without overpowering the heatmap colors.
const Color summaryCellTextDark = Color(0xFF000000);
const Color summaryCellTextLight = Color(0xFFFFFFFF);

Color summaryCellTextColorFor(Color fill) =>
    fill.computeLuminance() > 0.179 ? summaryCellTextDark : summaryCellTextLight;

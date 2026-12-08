import 'package:material_ui/material_ui.dart';

import '../../../theme/belief_colors.dart';
import '../logic/belief_band.dart';

/// The gauge ring color for a belief [rating], by its band.
Color beliefRingColorFor(int rating) => switch (beliefBandOf(rating)) {
  BeliefBand.low => beliefLowRingColor,
  BeliefBand.medium => beliefMediumRingColor,
  BeliefBand.high => beliefHighRingColor,
};

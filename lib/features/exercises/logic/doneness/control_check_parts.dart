import '../control_check_answers.dart';
import 'doneness.dart';

bool _controlFilled(ControlCheckAnswers a) => a.control != null;
bool _reasonFilled(ControlCheckAnswers a) => a.reason.trim().isNotEmpty;
bool _letGoFilled(ControlCheckAnswers a) => a.letGo.trim().isNotEmpty;

// With no choice yet the let-go part still applies.
bool _letGoApplies(ControlCheckAnswers a) =>
    a.control != ControlLevel.inControl;

/// The parts of Control check, in the order the intro sheet lists them.
const ExerciseParts<ControlCheckAnswers> controlCheckParts =
    ExerciseParts<ControlCheckAnswers>(
      parse: ControlCheckAnswers.fromJson,
      parts: [
        ExercisePart<ControlCheckAnswers>(
          key: 'control',
          label: 'Whether it is in your control',
          isFilled: _controlFilled,
        ),
        ExercisePart<ControlCheckAnswers>(
          key: 'reason',
          label: 'Why you think so',
          isFilled: _reasonFilled,
        ),
        ExercisePart<ControlCheckAnswers>(
          key: 'letGo',
          label: 'What could help you let go of the part you cannot control',
          isFilled: _letGoFilled,
          applies: _letGoApplies,
        ),
      ],
    );

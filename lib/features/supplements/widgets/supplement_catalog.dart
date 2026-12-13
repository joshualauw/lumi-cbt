import 'package:material_ui/material_ui.dart';

import '../logic/supplement_keys.dart';
import '../screens/assertiveness_regulator_edit_screen.dart';
import '../screens/assertiveness_regulator_screen.dart';
import '../screens/coping_kit_screen.dart';
import '../screens/people_around_me_screen.dart';
import '../screens/positive_goals_screen.dart';
import '../screens/knowing_yourself_edit_screen.dart';
import '../screens/knowing_yourself_screen.dart';

/// What the Supplements area, a supplement's own screen and the router need to
/// know about a supplement. A new supplement is one entry here: its routes
/// come from [slug] and its screen from [openBuilder].
class SupplementInfo {
  const SupplementInfo({
    required this.key,
    required this.slug,
    required this.name,
    required this.hint,
    required this.icon,
    required this.about,
    required this.holds,
    required this.openBuilder,
    this.editBuilder,
  });

  final String key;

  /// The supplement's name in paths, for example `coping-kit`.
  final String slug;
  final String name;

  /// The one-line hint on the card.
  final String hint;
  final IconData icon;

  /// What the supplement is, shown in its intro sheet.
  final String about;

  /// What it holds, one line each, shown in its intro sheet.
  final List<String> holds;

  /// Builds the supplement's own screen.
  final Widget Function() openBuilder;

  /// Builds the supplement's separate edit screen, when it has one.
  final Widget Function()? editBuilder;

  /// The prefix of this supplement's routes.
  String get basePath => '/supplements/$slug';
  String get openRoute => '$basePath/open';
  String get editRoute => '$openRoute/edit';
}

Widget _copingKit() => const CopingKitScreen();

/// Coping kit: the user's own list of things that help when anxious.
const SupplementInfo copingKitSupplement = SupplementInfo(
  key: SupplementKeys.copingKit,
  slug: 'coping-kit',
  name: 'Coping kit',
  hint: 'Things that help when you feel anxious',
  icon: Icons.volunteer_activism_outlined,
  about:
      'Your coping kit is a personal list of things that help when you feel '
      'anxious. Add a method when you find one, with a few words about how to '
      'do it, and come back to the list whenever you need it.',
  holds: ['Coping methods: a short name and what it is'],
  openBuilder: _copingKit,
);

Widget _knowingYourself() => const KnowingYourselfScreen();

Widget _knowingYourselfEdit() => const KnowingYourselfEditScreen();

/// Knowing yourself: unlimited lists of things the user knows about
/// themselves across Good, Neutral, and Bad.
const SupplementInfo knowingYourselfSupplement = SupplementInfo(
  key: SupplementKeys.knowingYourself,
  slug: 'knowing-yourself',
  name: 'Knowing yourself',
  hint: 'Things you know about yourself: good, neutral, and bad',
  icon: Icons.person_outline,
  about:
      'Write down what you know about yourself across good, neutral, and bad '
      'traits. Read them back whenever you need a grounded reminder, and '
      'update them anytime.',
  holds: ['Unlimited lists for Good, Neutral, and Bad'],
  openBuilder: _knowingYourself,
  editBuilder: _knowingYourselfEdit,
);

/// The title of the Knowing yourself edit screen, and the name of the pencil
/// that opens it.
const String knowingYourselfEditTitle = 'Edit knowing yourself';

Widget _peopleAroundMe() => const PeopleAroundMeScreen();

/// People around me: people in the user's life grouped by relationship, with
/// how easy it feels to talk with each person and optional notes.
const SupplementInfo peopleAroundMeSupplement = SupplementInfo(
  key: SupplementKeys.peopleAroundMe,
  slug: 'people-around-me',
  name: 'People around me',
  hint: 'People in your life and how easy it feels to talk with them',
  icon: Icons.groups_outlined,
  about:
      'Keep a map of the people in your life, which group they belong to, how '
      'easy it feels to talk with them, and what feels comfortable saying or '
      'asking. Update it over time as your comfort shifts.',
  holds: [
    'People grouped by Family, Friends, Work, Community, and Others',
    'Comfort level (1 to 5, low to high) and optional notes',
  ],
  openBuilder: _peopleAroundMe,
);

Widget _assertivenessRegulator() => const AssertivenessRegulatorScreen();

Widget _assertivenessRegulatorEdit() =>
    const AssertivenessRegulatorEditScreen();

/// Assertiveness regulator: living lists of situations where the user tends to
/// be passive, assertive, or aggressive.
const SupplementInfo assertivenessRegulatorSupplement = SupplementInfo(
  key: SupplementKeys.assertivenessRegulator,
  slug: 'assertiveness-regulator',
  name: 'Assertiveness regulator',
  hint: 'Situations where you tend to be passive, assertive, or aggressive',
  icon: Icons.tune,
  about:
      'Notice how your assertiveness shifts depending on the situation. Map '
      'where you tend to shrink, hold your ground, or push too hard, and '
      'update the lists as you notice new patterns.',
  holds: [
    'Situations where you tend to be passive',
    'Situations where you tend to be assertive',
    'Situations where you tend to be aggressive',
  ],
  openBuilder: _assertivenessRegulator,
  editBuilder: _assertivenessRegulatorEdit,
);

/// The title of the Assertiveness regulator edit screen, and the name of the
/// pencil that opens it.
const String assertivenessRegulatorEditTitle = 'Edit assertiveness regulator';

Widget _positiveGoals() => const PositiveGoalsScreen();

/// Positive goals: monthly and yearly checklists of goals the user sets and
/// checks off over time.
const SupplementInfo positiveGoalsSupplement = SupplementInfo(
  key: SupplementKeys.positiveGoals,
  slug: 'positive-goals',
  name: 'Positive goals',
  hint: 'Monthly and yearly goals you can check off',
  icon: Icons.flag_outlined,
  about:
      'Set positive goals for individual months or years and check them off as '
      'you go. Step back to review what you accomplished or step ahead to plan '
      'what you want to focus on next.',
  holds: [
    'Monthly goal checklists by month',
    'Yearly goal checklists by year',
  ],
  openBuilder: _positiveGoals,
);

/// Every supplement, in the order the app lists them.
const List<SupplementInfo> supplementCatalog = [
  copingKitSupplement,
  knowingYourselfSupplement,
  peopleAroundMeSupplement,
  assertivenessRegulatorSupplement,
  positiveGoalsSupplement,
];

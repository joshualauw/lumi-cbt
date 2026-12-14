import 'package:material_ui/material_ui.dart';

import '../../../shared/info_action.dart';
import '../../../shared/intro_sheet.dart';
import '../../exposures/widgets/exposures_card.dart';
import '../widgets/daily_basics_card.dart';
import '../widgets/day_panel.dart';
import '../widgets/month_calendar.dart';
import '../widgets/sleep_timer_bar.dart';

/// The Diary area: one month calendar with the selected day's entry under it,
/// scrolling as one page.
class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diary'),
        actions: [
          InfoIconButton(
            tooltip: 'About Diary',
            onPressed: () => showIntroSheet(
              context,
              icon: Icons.menu_book_outlined,
              name: 'Diary',
              about:
                  'Your daily check-in space. Pick any day up to today to see '
                  'or record how the day felt and what you did.',
              sectionTitle: "What's here",
              lines: const [
                'Mood (0–5 emoji) and an optional daily note',
                'Daily basics: sleep, movement, and eating',
                'Exposures: days you faced an anxious thought',
              ],
            ),
          ),
        ],
      ),
      body: ListView(
        children: const [
          SleepTimerBar(),
          MonthCalendar(),
          DayPanel(),
          DailyBasicsCard(),
          ExposuresCard(),
        ],
      ),
    );
  }
}

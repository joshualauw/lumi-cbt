import 'package:material_ui/material_ui.dart';

import '../../exposures/widgets/exposures_card.dart';
import '../widgets/daily_basics_card.dart';
import '../widgets/day_panel.dart';
import '../widgets/month_calendar.dart';

/// The Diary area: one month calendar with the selected day's entry under it,
/// scrolling as one page.
class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Diary')),
      body: ListView(
        children: const [
          MonthCalendar(),
          DayPanel(),
          DailyBasicsCard(),
          ExposuresCard(),
        ],
      ),
    );
  }
}

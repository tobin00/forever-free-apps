import 'package:material_ui/material_ui.dart';

import '../providers/multiple_choice_quiz_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/mc_quiz_screen.dart';

class DailyQuizScreen extends StatelessWidget {
  const DailyQuizScreen({super.key});

  @override
  Widget build(BuildContext context) => MCQuizScreen(
        provider: dailyQuizProvider,
        title: 'Daily journey',
        route: '/daily',
        onFinished: (ref, s) {
          // The first finish of the day is the one that counts.
          if (!ref.read(progressProvider).dailyDoneOn(clock())) {
            ref
                .read(progressProvider.notifier)
                .completeDaily(right: s.rightCount, total: s.total);
          }
        },
      );
}

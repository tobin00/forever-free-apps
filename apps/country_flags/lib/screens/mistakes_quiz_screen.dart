import 'package:material_ui/material_ui.dart';

import '../providers/multiple_choice_quiz_provider.dart';
import '../widgets/mc_quiz_screen.dart';

class MistakesQuizScreen extends StatelessWidget {
  const MistakesQuizScreen({super.key});

  @override
  Widget build(BuildContext context) => MCQuizScreen(
        provider: mistakesQuizProvider,
        title: 'Mistakes',
        route: '/mistakes',
        resultsOnQuit: true,
      );
}

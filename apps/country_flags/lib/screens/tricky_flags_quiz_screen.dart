import 'package:material_ui/material_ui.dart';

import '../providers/multiple_choice_quiz_provider.dart';
import '../widgets/mc_quiz_screen.dart';

class TrickyFlagsQuizScreen extends StatelessWidget {
  const TrickyFlagsQuizScreen({super.key});

  @override
  Widget build(BuildContext context) => MCQuizScreen(
        provider: trickyFlagsQuizProvider,
        title: 'Tricky flags',
        route: '/tricky-flags',
        resultsOnQuit: true,
      );
}

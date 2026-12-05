import 'package:material_ui/material_ui.dart';

import '../providers/multiple_choice_quiz_provider.dart';
import '../widgets/mc_quiz_screen.dart';

class MultipleChoiceQuizScreen extends StatelessWidget {
  const MultipleChoiceQuizScreen({super.key});

  @override
  Widget build(BuildContext context) => MCQuizScreen(
        provider: multipleChoiceQuizProvider,
        title: 'Multiple choice',
        route: '/multiple-choice',
        resultsOnQuit: true,
      );
}

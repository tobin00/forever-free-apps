import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/custom_quiz_config.dart';
import '../providers/multiple_choice_quiz_provider.dart';
import '../widgets/mc_quiz_screen.dart';

class CustomQuizScreen extends ConsumerWidget {
  final CustomQuizConfig config;

  const CustomQuizScreen({super.key, required this.config});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final loopForever = ref.watch(customQuizConfigProvider).loopForever;
    // Loop-forever quizzes go straight home on X (no results).
    return MCQuizScreen(
      provider: customQuizProvider,
      title: 'Custom quiz',
      route: '/custom-quiz',
      resultsOnQuit: !loopForever,
    );
  }
}

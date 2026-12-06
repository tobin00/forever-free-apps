import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'models/round_result.dart';
import 'providers/theme_mode_provider.dart';
import 'screens/about_screen.dart';
import 'screens/home_screen.dart';
import 'screens/letter_quiz_screen.dart';
import 'screens/reference_screen.dart';
import 'screens/results_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/voice_quiz_screen.dart';
import 'screens/word_quiz_screen.dart';
import 'theme/notes_theme.dart';

/// The app's name on screen and in the app switcher.
const appName = 'Say the Alphabet';

/// The app-wide router; tests reset it between cases.
@visibleForTesting
GoRouter get appRouter => _router;

// Home is the hub: every other screen is pushed on top of it, so the system
// back button returns home, and quiz progress (kept in providers) survives a
// trip back to Home and in again.
final _router = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/reference', builder: (_, __) => const ReferenceScreen()),
    GoRoute(path: '/letter-quiz', builder: (_, __) => const LetterQuizScreen()),
    GoRoute(path: '/word-quiz', builder: (_, __) => const WordQuizScreen()),
    GoRoute(path: '/voice-quiz', builder: (_, __) => const VoiceQuizScreen()),
    GoRoute(
      path: '/results',
      builder: (_, state) => ResultsScreen(
        result: state.extra as RoundResult? ??
            const RoundResult(kind: 'letters', right: 0, answered: 0),
      ),
    ),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
  ],
);

class NatoAlphabetApp extends ConsumerWidget {
  const NatoAlphabetApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: buildNotesTheme(Brightness.light),
      darkTheme: buildNotesTheme(Brightness.dark),
      themeMode: themeMode,
      routerConfig: _router,
    );
  }
}

/// Leaves a pushed screen: back to where it came from, or Home if it was
/// opened directly.
void leaveScreen(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/');
  }
}

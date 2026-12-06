// Store screenshots. Runs on a device or emulator and sends each picture to
// the host-side driver, which saves it under screenshots/:
//
//   cd apps/interval_timer
//   flutter drive --profile \
//     --driver integration_test/test_driver/screenshots_driver.dart \
//     --target integration_test/screenshots_test.dart -d emulator-5554
//
// The workout clock is replaced by one this test sets, so every picture shows
// the same moment. See docs/interval_timer/STORE-LISTING.md for the slots.

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:interval_timer/app.dart';
import 'package:interval_timer/audio/beeper.dart';
import 'package:interval_timer/providers/app_providers.dart';
import 'package:interval_timer/screens/run_screen.dart';
import 'package:interval_timer/theme/timer_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SilentCues implements CuePlayer {
  @override
  Future<void> prepare(BeepSound sound, double volume) async {}
  @override
  Future<void> beep({required bool isFinal}) async {}
  @override
  Future<void> dispose() async {}
}

Map<String, Object> _workout(String name, int work, int rest, int rounds) => {
      'id': name.toLowerCase().replaceAll(' ', '-'),
      'name': name,
      'work': work,
      'rest': rest,
      'rounds': rounds,
      'total': (work + rest) * rounds,
    };

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture store screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({
      'themeMode': 'light',
      'workouts': jsonEncode([
        _workout('Tabata', 20, 10, 8),
        _workout('Hill sprints', 30, 90, 6),
        _workout('Plank ladder', 45, 15, 5),
        _workout('Boxing rounds', 180, 60, 6),
      ]),
    });

    var now = Duration.zero;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        cuePlayerFactoryProvider.overrideWithValue(() => _SilentCues()),
        runClockProvider.overrideWithValue(() => now),
      ],
      child: const IntervalTimerApp(),
    ));
    await tester.pumpAndSettle();
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(IntervalTimerApp)));
    Future<void> settings(TimerSettings Function(TimerSettings s) change) async {
      final n = container.read(settingsProvider.notifier);
      await n.update(change(container.read(settingsProvider)));
    }

    // The run screen's ticker never stops, so pump frames instead of settling.
    Future<void> at(double seconds) async {
      now = Duration(milliseconds: (seconds * 1000).round());
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
    }

    // ── 1. The builder ──────────────────────────────────────────────────────
    await tester.tap(find.byType(TextField));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Morning intervals');
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await binding.takeScreenshot('01_builder');

    // ── 2–4. Running: work, rest, and the last seconds in Big numbers ───────
    await tester.ensureVisible(find.text('Start'));
    await tester.tap(find.text('Start'));
    await at(0);
    await at(0); // let the page transition finish
    await at(137); // round 3, work, 0:23 left
    await binding.takeScreenshot('02_run_work');
    await at(168); // round 3, rest, 0:12 left
    await binding.takeScreenshot('03_run_rest');
    await settings((s) => s.copyWith(style: DialStyle.big));
    await at(277.4); // round 5, the last 3 seconds of work
    await binding.takeScreenshot('04_run_final_seconds');

    // ── 7. Dark mode, back to the ring ──────────────────────────────────────
    await settings((s) => s.copyWith(style: DialStyle.ring, themeMode: ThemeMode.dark));
    await at(381); // round 7, work, 0:39 left
    await binding.takeScreenshot('07_run_dark');
    await settings((s) => s.copyWith(themeMode: ThemeMode.light));

    // ── 5. Finished: the summary and share card ─────────────────────────────
    await at(600);
    await tester.pumpAndSettle();
    await binding.takeScreenshot('05_complete');

    // ── 6. Saved workouts ───────────────────────────────────────────────────
    await tester.scrollUntilVisible(find.text('Back to the builder'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Back to the builder'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Saved workouts'));
    await tester.tap(find.text('Saved workouts'));
    await tester.pumpAndSettle();
    await binding.takeScreenshot('06_saved');
  }, timeout: const Timeout(Duration(minutes: 3)));
}

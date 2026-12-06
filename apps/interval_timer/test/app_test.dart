import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interval_timer/app.dart';
import 'package:interval_timer/audio/beeper.dart';
import 'package:interval_timer/screens/run_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeCues implements CuePlayer {
  final beeps = <bool>[];
  @override
  Future<void> prepare(BeepSound sound, double volume) async {}
  @override
  Future<void> beep({required bool isFinal}) async => beeps.add(isFinal);
  @override
  Future<void> dispose() async {}
}

void main() {
  late FakeCues cues;
  late List<bool> wake;

  Widget app() => ProviderScope(
        overrides: [
          cuePlayerFactoryProvider.overrideWithValue(() => cues),
          wakeLockProvider.overrideWithValue((on) async => wake.add(on)),
        ],
        child: const IntervalTimerApp(),
      );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cues = FakeCues();
    wake = [];
  });

  testWidgets('rounds update the total', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('30:00'), findsOneWidget);
    await tester.tap(find.byTooltip('Decrease rounds'));
    await tester.pump();
    expect(find.text('29:00'), findsOneWidget);
  });

  testWidgets('save adds the workout to the list', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Workout name'), 'Tabata');
    await tester.scrollUntilVisible(find.text('Save workout'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Save workout'));
    await tester.pumpAndSettle();
    expect(find.text('No saved workouts yet.'), findsNothing);
    expect(find.text('Tabata'), findsWidgets);
  });

  testWidgets('a workout runs, keeps the screen on and ends', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start workout'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('WORK'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(wake, [true]);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    expect(wake.last, isFalse);

    await tester.tap(find.byTooltip('End workout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('End'));
    await tester.pumpAndSettle();
    expect(find.text('Build a workout'), findsOneWidget);
  });
}

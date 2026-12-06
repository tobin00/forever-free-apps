import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:interval_timer/app.dart';
import 'package:interval_timer/audio/beeper.dart';
import 'package:interval_timer/models/workout.dart';
import 'package:interval_timer/screens/complete_screen.dart';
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

  Future<void> tapTip(WidgetTester tester, String tip) async {
    await tester.ensureVisible(find.byTooltip(tip).first);
    await tester.tap(find.byTooltip(tip).first);
    await tester.pump();
  }

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    cues = FakeCues();
    wake = [];
  });

  testWidgets('the builder opens on an even workout with no note', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('Interval Timer'), findsOneWidget);
    expect(find.text('10:00'), findsOneWidget);
    expect(find.textContaining('shorter'), findsNothing);
  });

  testWidgets('rounds update the total, and an uneven total notes the short round', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tapTip(tester, 'One round fewer');
    expect(find.text('9:00'), findsOneWidget);
    expect(find.text('9'), findsOneWidget);

    await tapTip(tester, '30 seconds more');
    expect(find.text('9:30'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
    expect(find.text('The last round is shorter: 30 seconds.'), findsOneWidget);

    // Changing rounds again makes it even, and the note goes.
    await tapTip(tester, 'One round more');
    expect(find.text('11:00'), findsOneWidget);
    expect(find.textContaining('shorter'), findsNothing);
  });

  testWidgets('work time steps by 5 seconds and keeps the total linked', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tapTip(tester, 'More work time');
    expect(find.text('0:45'), findsOneWidget);
    expect(find.text('10:50'), findsOneWidget);
  });

  testWidgets('save, then delete with undo on the saved screen', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tabata');
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved "Tabata" on this phone'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5)); // let the snackbar go
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Saved workouts'));
    await tester.tap(find.text('Saved workouts'));
    await tester.pumpAndSettle();
    expect(find.text('Tabata'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete Tabata'));
    await tester.pumpAndSettle();
    expect(find.text('Tabata'), findsNothing);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Tabata'), findsOneWidget);
  });

  testWidgets('a workout runs, pauses, keeps the screen on and ends to a summary', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Work'), findsOneWidget);
    expect(find.text('Keep going'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);
    expect(wake, [true]);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(find.text('Resume'), findsOneWidget);
    expect(find.text('PAUSED'), findsOneWidget);
    expect(wake.last, isFalse);

    await tester.tap(find.text('End'));
    await tester.pumpAndSettle();
    expect(find.text('End this workout?'), findsOneWidget);
    await tester.tap(find.text('End and see summary'));
    await tester.pumpAndSettle();
    expect(find.text('Good effort.'), findsOneWidget);
    expect(find.text('SHARE CARD'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Back to the builder'), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Back to the builder'));
    await tester.pumpAndSettle();
    expect(find.text('Interval Timer'), findsOneWidget);
  });

  test('workoutTotals splits work, rest and rounds', () {
    const w = Workout(id: '', name: 'x', work: 40, rest: 20, rounds: 10, totalSeconds: 630);
    expect(workoutTotals(w, 630), (work: 430, rest: 200, rounds: 11));
    expect(workoutTotals(w, 50), (work: 40, rest: 10, rounds: 1));
  });
}

import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('shows all 26 code words', (tester) async {
    await pumpApp(tester, route: '/reference');
    // The ICAO spelling is Alfa, not Alpha.
    expect(find.text('Alfa'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Zulu'), 500);
    expect(find.text('Zulu'), findsOneWidget);
  });

  testWidgets('shows letters, stressed pronunciations and play buttons',
      (tester) async {
    await pumpApp(tester, route: '/reference');
    expect(find.text('A'), findsWidgets);
    expect(find.text('AL-fah'), findsOneWidget);
    expect(find.byTooltip('Play Alfa'), findsOneWidget);
  });
}

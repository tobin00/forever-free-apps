import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

void main() {
  test('donation is allowed on Android and never on iOS', () {
    expect(Brand.donationAllowedOn(TargetPlatform.android), isTrue);
    expect(Brand.donationAllowedOn(TargetPlatform.iOS), isFalse);
  });

  for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
    testWidgets('About page donation button on ${platform.name}',
        (tester) async {
      debugDefaultTargetPlatformOverride = platform;
      try {
        await tester
            .pumpWidget(const MaterialApp(home: AboutPage(appName: 'Test')));
        final shown = platform != TargetPlatform.iOS;
        expect(
            find.byType(DonationButton), shown ? findsOneWidget : findsNothing);
        expect(find.text(Brand.donationParagraph),
            shown ? findsOneWidget : findsNothing);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  }
}

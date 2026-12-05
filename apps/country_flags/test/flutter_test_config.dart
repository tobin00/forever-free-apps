import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

import 'package:ff_country_flags/theme/flags_theme.dart';

/// Loads the bundled fonts before any test runs. Otherwise they finish loading
/// in the middle of a frame, text changes size between layout and paint, and
/// the framework's TextPainter assertion fails.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  AppTypography.buildTextTheme(Colors.black, Colors.black);
  for (final style in AppStyle.values) {
    for (final b in Brightness.values) {
      final p = FlagsPalette.of(style, b);
      buildFlagsTheme(style, b);
      // Exactly the bundled weights (assets/google_fonts/).
      for (final w in [FontWeight.w400, FontWeight.w600, FontWeight.w700]) {
        p.body(14, weight: w);
      }
      p.body(14, weight: style == AppStyle.atlas ? FontWeight.w500 : FontWeight.w800);
      p.display(20);
      p.display(20, weight: FontWeight.w600);
    }
  }
  await GoogleFonts.pendingFonts();
  await testMain();
}

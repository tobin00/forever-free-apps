import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:interval_timer/theme/timer_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

/// Loads the bundled fonts before tests run so text doesn't change size
/// mid-frame.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  AppTypography.buildTextTheme(Colors.black, Colors.black);
  for (final b in Brightness.values) {
    buildFieldTheme(b);
    final p = FieldPalette.of(b);
    p.display(20);
    p.body(14);
    p.body(14, weight: FontWeight.w600);
  }
  await GoogleFonts.pendingFonts();
  await testMain();
}

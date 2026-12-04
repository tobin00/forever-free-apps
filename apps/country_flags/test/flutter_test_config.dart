import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

/// Loads the bundled fonts before any test runs. Otherwise they finish loading
/// in the middle of a frame, text changes size between layout and paint, and
/// the framework's TextPainter assertion fails.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  AppTypography.buildTextTheme(Colors.black, Colors.black);
  await GoogleFonts.pendingFonts();
  await testMain();
}

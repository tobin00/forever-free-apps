import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

/// Loads the bundled fonts before tests run so text doesn't change size
/// mid-frame.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  AppTypography.buildTextTheme(Colors.black, Colors.black);
  AppTheme.light;
  AppTheme.dark;
  await GoogleFonts.pendingFonts();
  await testMain();
}

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nato_alphabet/theme/notes_theme.dart';
import 'package:shared_app_core/shared_app_core.dart';

/// Loads the bundled fonts before any test runs. Otherwise they finish loading
/// in the middle of a frame, text changes size between layout and paint, and
/// the framework's TextPainter assertion fails.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  AppTypography.buildTextTheme(Colors.black, Colors.black);
  buildNotesTheme(Brightness.light);
  const p = NotesPalette.light;
  // Ask for every weight the screens use, so each bundled file is loaded.
  p.display(10);
  p.display(10, weight: FontWeight.w600);
  for (final w in [
    FontWeight.w400,
    FontWeight.w500,
    FontWeight.w600,
    FontWeight.w700,
  ]) {
    p.body(10, weight: w);
  }
  p.tape(10);
  p.tape(10, bold: true);
  await GoogleFonts.pendingFonts();
  await testMain();
}

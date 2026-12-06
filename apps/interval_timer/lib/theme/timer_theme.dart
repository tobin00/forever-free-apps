import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';

/// How the running screen draws the countdown.
enum DialStyle {
  ring('Ring', 'The phase ring, the overall ring, the time and Next.'),
  big('Big numbers', 'The time as large as it fits, for reading across a room.'),
  calm('Calm', 'No bounce in the last 3 seconds. The pips and beeps stay.');

  final String label;
  final String description;
  const DialStyle(this.label, this.description);
}

/// The Field Day look: a training log on warm paper, in the Flags of the World
/// palette. Read it with `context.field`.
@immutable
class FieldPalette extends ThemeExtension<FieldPalette> {
  final Brightness brightness;
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color muted;
  final Color line;
  final Color primary;
  final Color onPrimary;

  /// Work: terracotta. Rest: teal. Each has a solid colour for rings and
  /// buttons, the text on it, and a tint for the running screen's background.
  final Color work;
  final Color onWork;
  final Color workTint;
  final Color rest;
  final Color onRest;
  final Color restTint;

  /// The thin whole-workout ring and small highlights.
  final Color overall;

  const FieldPalette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.muted,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.work,
    required this.onWork,
    required this.workTint,
    required this.rest,
    required this.onRest,
    required this.restTint,
    required this.overall,
  });

  bool get isDark => brightness == Brightness.dark;
  Color get track => ink.withValues(alpha: isDark ? 0.14 : 0.12);

  Color phase(Phase p) => p == Phase.work ? work : rest;
  Color onPhase(Phase p) => p == Phase.work ? onWork : onRest;
  Color tint(Phase p) => p == Phase.work ? workTint : restTint;

  static const radius = 14.0;

  static const light = FieldPalette(
    brightness: Brightness.light,
    bg: Color(0xFFF3EAD7),
    surface: Color(0xFFFBF5E8),
    surface2: Color(0xFFEDE1C8),
    ink: Color(0xFF2A2118),
    muted: Color(0xFF65584A),
    line: Color(0xFFD8C8A8),
    primary: Color(0xFF1F5C63),
    onPrimary: Color(0xFFFBF5E8),
    work: Color(0xFFB4492D),
    onWork: Color(0xFFFBF5E8),
    workTint: Color(0xFFF4D9C9),
    rest: Color(0xFF1F5C63),
    onRest: Color(0xFFFBF5E8),
    restTint: Color(0xFFD3E4E1),
    overall: Color(0xFF8F6316),
  );

  static const dark = FieldPalette(
    brightness: Brightness.dark,
    bg: Color(0xFF1B1712),
    surface: Color(0xFF262019),
    surface2: Color(0xFF30291F),
    ink: Color(0xFFF1E6D0),
    muted: Color(0xFFBCAB8F),
    line: Color(0xFF41372A),
    primary: Color(0xFF5FA8AC),
    onPrimary: Color(0xFF14110D),
    work: Color(0xFFE07A55),
    onWork: Color(0xFF14110D),
    workTint: Color(0xFF3A2017),
    rest: Color(0xFF5FA8AC),
    onRest: Color(0xFF14110D),
    restTint: Color(0xFF15302F),
    overall: Color(0xFFE3B456),
  );

  static FieldPalette of(Brightness b) => b == Brightness.dark ? dark : light;

  /// Headings, numbers and labels: Nunito Bold, the weight bundled in
  /// shared_app_core (the app never downloads fonts).
  TextStyle display(double size, {Color? color, double height = 1.1}) => GoogleFonts.nunito(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color ?? ink,
        height: height,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// Small capitals labels ("WORKOUT NAME").
  TextStyle label({Color? color}) =>
      display(12, color: color ?? muted, height: 1.2).copyWith(letterSpacing: 1.2);

  /// Body text: Inter, bundled in shared_app_core.
  TextStyle body(double size, {Color? color, FontWeight weight = FontWeight.w400, double height = 1.4}) =>
      GoogleFonts.inter(fontSize: size, fontWeight: weight, color: color ?? ink, height: height);

  @override
  FieldPalette copyWith() => this;

  @override
  FieldPalette lerp(ThemeExtension<FieldPalette>? other, double t) =>
      other is FieldPalette && t >= 0.5 ? other : this;
}

extension FieldContext on BuildContext {
  FieldPalette get field => Theme.of(this).extension<FieldPalette>() ?? FieldPalette.light;
}

ThemeData buildFieldTheme(Brightness b) {
  final p = FieldPalette.of(b);
  GoogleFonts.config.allowRuntimeFetching = false;
  final scheme = ColorScheme(
    brightness: b,
    primary: p.primary,
    onPrimary: p.onPrimary,
    secondary: p.work,
    onSecondary: p.onWork,
    error: p.work,
    onError: p.onWork,
    surface: p.surface,
    onSurface: p.ink,
    onSurfaceVariant: p.muted,
    outline: p.line,
    outlineVariant: p.line,
    surfaceContainerHighest: p.surface2,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(16));
  return ThemeData(
    useMaterial3: true,
    brightness: b,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    extensions: [p],
    textTheme: TextTheme(
      displayLarge: p.display(57),
      headlineMedium: p.display(28),
      headlineSmall: p.display(24),
      titleLarge: p.display(22),
      titleMedium: p.body(16, weight: FontWeight.w600),
      bodyLarge: p.body(16),
      bodyMedium: p.body(14),
      bodySmall: p.body(13, color: p.muted),
      labelLarge: p.display(16),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: p.display(24),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        minimumSize: const Size(48, 56),
        shape: shape,
        textStyle: p.display(18),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.primary,
        minimumSize: const Size(48, 56),
        side: BorderSide(color: p.primary, width: 2),
        shape: shape,
        textStyle: p.display(18),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.primary,
        minimumSize: const Size(48, 48),
        textStyle: p.display(16),
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(foregroundColor: p.ink, minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.bg,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(FieldPalette.radius), borderSide: BorderSide(color: p.line, width: 2)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(FieldPalette.radius), borderSide: BorderSide(color: p.line, width: 2)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(FieldPalette.radius), borderSide: BorderSide(color: p.primary, width: 2)),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        minimumSize: const Size(48, 48),
        selectedBackgroundColor: p.primary,
        selectedForegroundColor: p.onPrimary,
        foregroundColor: p.ink,
        side: BorderSide(color: p.line, width: 1.5),
        textStyle: p.display(15),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.onPrimary : p.muted),
      trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? p.primary : p.surface2),
    ),
    sliderTheme: SliderThemeData(activeTrackColor: p.primary, thumbColor: p.primary, inactiveTrackColor: p.line),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.ink,
      contentTextStyle: p.body(15, color: p.bg, weight: FontWeight.w600),
      actionTextColor: p.bg,
      behavior: SnackBarBehavior.floating,
    ),
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: p.bg),
    dialogTheme: DialogThemeData(backgroundColor: p.bg),
    dividerTheme: DividerThemeData(color: p.line),
  );
}

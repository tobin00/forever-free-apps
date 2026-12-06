import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The Field Notes look: a radio operator's logbook on warm paper. Shares its
/// paper, ink, teal and terracotta with the Atlas look of Flags of the World,
/// so the two apps sit together as a family. Read it with `context.palette`.
@immutable
class NotesPalette extends ThemeExtension<NotesPalette> {
  final Brightness brightness;

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color muted;
  final Color line;

  /// The main action colour (buttons, progress, letters) and the text on it.
  final Color primary;
  final Color onPrimary;

  /// Terracotta: stamps, the airmail edge and the second accent.
  final Color accent;
  final Color onAccent;

  /// Mustard: streaks and postmarks.
  final Color highlight;

  /// Right and wrong. Blue-green against orange-red, so they differ in
  /// lightness and hue, and they always come with an icon and words.
  final Color right;
  final Color wrong;

  const NotesPalette({
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.muted,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.accent,
    required this.onAccent,
    required this.highlight,
    required this.right,
    required this.wrong,
  });

  bool get isDark => brightness == Brightness.dark;

  /// Corner radius for cards and tiles.
  double get radius => 14;

  /// Corner radius for the large buttons: pills.
  double get buttonRadius => 28;

  /// A light wash of [c] on the card colour, for feedback panels.
  Color tint(Color c) =>
      Color.alphaBlend(c.withValues(alpha: isDark ? 0.22 : 0.13), surface);

  /// Big display type: Fraunces.
  TextStyle display(double size, {Color? color, FontWeight? weight}) =>
      GoogleFonts.fraunces(
        fontSize: size,
        color: color ?? ink,
        height: 1.1,
        fontWeight: weight ?? FontWeight.w800,
        letterSpacing: -0.01 * size,
      );

  /// Interface text: Inter.
  TextStyle body(double size,
          {Color? color, FontWeight? weight, double? height}) =>
      GoogleFonts.inter(
        fontSize: size,
        color: color ?? ink,
        fontWeight: weight ?? FontWeight.w400,
        height: height ?? 1.45,
      );

  /// Code words and pronunciations, like teleprinter tape: Courier Prime.
  TextStyle tape(double size,
          {Color? color, bool bold = false, double letterSpacing = 0.3}) =>
      GoogleFonts.courierPrime(
        fontSize: size,
        color: color ?? ink,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        height: 1.3,
        letterSpacing: letterSpacing,
      );

  /// Small capitals labels ("LETTERS YOU KNOW").
  TextStyle eyebrow({Color? color}) =>
      body(12, color: color ?? muted, weight: FontWeight.w600)
          .copyWith(letterSpacing: 1.3);

  static const light = NotesPalette(
    brightness: Brightness.light,
    bg: Color(0xFFF3EAD7),
    surface: Color(0xFFFBF5E8),
    surface2: Color(0xFFEDE1C8),
    ink: Color(0xFF2A2118),
    muted: Color(0xFF65553F),
    line: Color(0xFFD8C8A8),
    primary: Color(0xFF1F5C63),
    onPrimary: Color(0xFFFFF8EC),
    accent: Color(0xFFB4492D),
    onAccent: Color(0xFFFFF8EC),
    highlight: Color(0xFF9A6A12),
    right: Color(0xFF1F5C63),
    wrong: Color(0xFFA63F25),
  );

  static const dark = NotesPalette(
    brightness: Brightness.dark,
    bg: Color(0xFF1B1712),
    surface: Color(0xFF262019),
    surface2: Color(0xFF302920),
    ink: Color(0xFFF1E6D0),
    muted: Color(0xFFBCAB8F),
    line: Color(0xFF3E352A),
    primary: Color(0xFF5FA8AC),
    onPrimary: Color(0xFF1B1712),
    accent: Color(0xFFE07A55),
    onAccent: Color(0xFF1B1712),
    highlight: Color(0xFFE3B456),
    right: Color(0xFF6FC3B8),
    wrong: Color(0xFFF08A6E),
  );

  static NotesPalette of(Brightness b) => b == Brightness.dark ? dark : light;

  @override
  NotesPalette copyWith() => this;

  @override
  NotesPalette lerp(NotesPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension NotesPaletteContext on BuildContext {
  NotesPalette get palette =>
      Theme.of(this).extension<NotesPalette>() ?? NotesPalette.light;
}

/// Builds the Material theme for one brightness, so stock widgets (app bars,
/// switches, dialogs) match the custom screens.
ThemeData buildNotesTheme(Brightness brightness) {
  // The fonts are bundled (assets/google_fonts/ here and in shared_app_core);
  // the app promises to work without internet access.
  GoogleFonts.config.allowRuntimeFetching = false;
  final p = NotesPalette.of(brightness);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    secondary: p.accent,
    onSecondary: p.onAccent,
    error: p.wrong,
    onError: p.onAccent,
    surface: p.surface,
    onSurface: p.ink,
    onSurfaceVariant: p.muted,
    outline: p.line,
    outlineVariant: p.line,
    surfaceContainerHighest: p.surface2,
    primaryContainer: p.tint(p.primary),
    onPrimaryContainer: p.ink,
  );
  TextStyle t(double size, FontWeight w) => p.body(size, weight: w);
  final textTheme = TextTheme(
    displayLarge: p.display(34),
    displayMedium: p.display(28),
    displaySmall: p.display(24),
    headlineMedium: p.display(22),
    titleLarge: p.display(20),
    titleMedium: t(16, FontWeight.w600),
    titleSmall: t(14, FontWeight.w600),
    bodyLarge: t(16, FontWeight.w400),
    bodyMedium: t(14, FontWeight.w400),
    bodySmall: p.body(12, color: p.muted),
    labelLarge: t(15, FontWeight.w700),
    labelMedium: t(12, FontWeight.w600),
  );
  final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(p.buttonRadius));
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: p.bg,
    canvasColor: p.bg,
    textTheme: textTheme,
    extensions: [p],
    dividerColor: p.line,
    appBarTheme: AppBarTheme(
      backgroundColor: p.bg,
      foregroundColor: p.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      titleTextStyle: textTheme.titleLarge,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
        disabledBackgroundColor: p.line,
        minimumSize: const Size(64, 52),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: p.primary,
        side: BorderSide(color: p.primary, width: 2),
        minimumSize: const Size(64, 52),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.primary,
        textStyle: textTheme.labelLarge,
        minimumSize: const Size(48, 48),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: WidgetStatePropertyAll(BorderSide(color: p.line, width: 1.5)),
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.primary : p.surface,
        ),
        foregroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected) ? p.onPrimary : p.ink,
        ),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.onPrimary : p.muted,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? p.primary : p.surface2,
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.primary,
      linearTrackColor: p.line,
    ),
    listTileTheme: ListTileThemeData(iconColor: p.muted, textColor: p.ink),
    iconTheme: IconThemeData(color: p.ink),
    dialogTheme: DialogThemeData(backgroundColor: p.surface),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.ink,
      contentTextStyle: p.body(14, color: p.bg),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// The two looks the app offers. Atlas is the default; Arcade is chosen in
/// Settings.
enum AppStyle {
  atlas('Atlas', 'Warm paper, stamps and postcards'),
  arcade('Arcade', 'Neon, scores and combos');

  final String label;
  final String description;
  const AppStyle(this.label, this.description);
}

/// Every colour and style choice a screen needs, for the current look and
/// brightness. Read it with `context.palette`.
@immutable
class FlagsPalette extends ThemeExtension<FlagsPalette> {
  final AppStyle style;
  final Brightness brightness;

  final Color bg;
  final Color surface;
  final Color surface2;
  final Color ink;
  final Color muted;
  final Color line;

  /// The main action colour (buttons, progress) and the text on it.
  final Color primary;
  final Color onPrimary;

  /// The second accent (the big Flashcards tile, highlights).
  final Color secondary;
  final Color onSecondary;

  final Color right;
  final Color wrong;

  /// Streaks and stamps.
  final Color highlight;

  /// An unfilled dot on the passport map.
  final Color dot;

  final Map<String, Color> regions;

  const FlagsPalette({
    required this.style,
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.ink,
    required this.muted,
    required this.line,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
    required this.right,
    required this.wrong,
    required this.highlight,
    required this.dot,
    required this.regions,
  });

  bool get isArcade => style == AppStyle.arcade;
  bool get isDark => brightness == Brightness.dark;

  /// Corner radius for cards and tiles.
  double get radius => isArcade ? 16 : 14;

  /// Corner radius for the large buttons: pills in Atlas, chunky in Arcade.
  double get buttonRadius => isArcade ? 16 : 28;

  Color regionColor(String region) => regions[region] ?? primary;

  /// Big display type: Fraunces in Atlas, Bungee in Arcade. Arcade headlines
  /// are written in capitals by the caller ([display] does not change case).
  TextStyle display(double size, {Color? color, FontWeight? weight}) {
    final c = color ?? ink;
    if (isArcade) {
      return GoogleFonts.bungee(fontSize: size, color: c, height: 1.05);
    }
    return GoogleFonts.fraunces(
      fontSize: size,
      color: c,
      height: 1.1,
      fontWeight: weight ?? FontWeight.w800,
      letterSpacing: -0.01 * size,
    );
  }

  /// Small caps-style labels ("FLAG PASSPORT", "DAILY JOURNEY").
  TextStyle eyebrow({Color? color}) => body(
        12,
        color: color ?? muted,
        weight: isArcade ? FontWeight.w800 : FontWeight.w600,
      ).copyWith(letterSpacing: isArcade ? 1.7 : 1.3);

  TextStyle body(double size, {Color? color, FontWeight? weight, double? height}) {
    final c = color ?? ink;
    final w = weight ?? FontWeight.w400;
    return isArcade
        ? GoogleFonts.sora(fontSize: size, color: c, fontWeight: w, height: height ?? 1.45)
        : GoogleFonts.inter(fontSize: size, color: c, fontWeight: w, height: height ?? 1.45);
  }

  static const atlasLight = FlagsPalette(
    style: AppStyle.atlas,
    brightness: Brightness.light,
    bg: Color(0xFFF3EAD7),
    surface: Color(0xFFFBF5E8),
    surface2: Color(0xFFEDE1C8),
    ink: Color(0xFF2A2118),
    muted: Color(0xFF65553F),
    line: Color(0xFFD8C8A8),
    primary: Color(0xFF1F5C63),
    onPrimary: Color(0xFFFFF8EC),
    secondary: Color(0xFFB4492D),
    onSecondary: Color(0xFFFFF8EC),
    right: Color(0xFF1F5C63),
    wrong: Color(0xFFB4492D),
    highlight: Color(0xFFB4492D),
    dot: Color(0xFFDCCDAE),
    regions: {
      'Europe': Color(0xFF1F5C63),
      'Africa': Color(0xFFC8902A),
      'Asia': Color(0xFF7A4B6E),
      'Americas': Color(0xFFB4492D),
      'Oceania': Color(0xFF5F6E33),
    },
  );

  static const atlasDark = FlagsPalette(
    style: AppStyle.atlas,
    brightness: Brightness.dark,
    bg: Color(0xFF1B1712),
    surface: Color(0xFF262019),
    surface2: Color(0xFF302920),
    ink: Color(0xFFF1E6D0),
    muted: Color(0xFFBCAB8F),
    line: Color(0xFF3E352A),
    primary: Color(0xFF5FA8AC),
    onPrimary: Color(0xFF1B1712),
    secondary: Color(0xFFE07A55),
    onSecondary: Color(0xFF1B1712),
    right: Color(0xFF5FA8AC),
    wrong: Color(0xFFE07A55),
    highlight: Color(0xFFE3B456),
    dot: Color(0xFF3A3127),
    regions: {
      'Europe': Color(0xFF5FA8AC),
      'Africa': Color(0xFFE3B456),
      'Asia': Color(0xFFC58DB7),
      'Americas': Color(0xFFE07A55),
      'Oceania': Color(0xFFA9B86F),
    },
  );

  static const arcadeDark = FlagsPalette(
    style: AppStyle.arcade,
    brightness: Brightness.dark,
    bg: Color(0xFF0E0F1A),
    surface: Color(0xFF181A2B),
    surface2: Color(0xFF22253A),
    ink: Color(0xFFF4F5FF),
    muted: Color(0xFFA3A7C7),
    line: Color(0xFF2E3150),
    primary: Color(0xFFFFD23F),
    onPrimary: Color(0xFF15162B),
    secondary: Color(0xFFFF3D7F),
    onSecondary: Color(0xFF15162B),
    right: Color(0xFF2EE6D6),
    wrong: Color(0xFFFF3D7F),
    highlight: Color(0xFFFFD23F),
    dot: Color(0xFF2A2E4A),
    regions: {
      'Europe': Color(0xFF2EE6D6),
      'Africa': Color(0xFFFFD23F),
      'Asia': Color(0xFFA98BFF),
      'Americas': Color(0xFFFF3D7F),
      'Oceania': Color(0xFFA6F04A),
    },
  );

  static const arcadeLight = FlagsPalette(
    style: AppStyle.arcade,
    brightness: Brightness.light,
    bg: Color(0xFFF4F2FF),
    surface: Color(0xFFFFFFFF),
    surface2: Color(0xFFECE9FB),
    ink: Color(0xFF15162B),
    muted: Color(0xFF55597A),
    line: Color(0xFFD9D5F0),
    primary: Color(0xFFFFC400),
    onPrimary: Color(0xFF15162B),
    secondary: Color(0xFFC2185B),
    onSecondary: Color(0xFFFFFFFF),
    right: Color(0xFF00796B),
    wrong: Color(0xFFC2185B),
    highlight: Color(0xFF6D3FE0),
    dot: Color(0xFFDCD8F2),
    regions: {
      'Europe': Color(0xFF00796B),
      'Africa': Color(0xFFE0A800),
      'Asia': Color(0xFF6D3FE0),
      'Americas': Color(0xFFC2185B),
      'Oceania': Color(0xFF4E7F12),
    },
  );

  static FlagsPalette of(AppStyle style, Brightness brightness) =>
      switch ((style, brightness)) {
        (AppStyle.atlas, Brightness.light) => atlasLight,
        (AppStyle.atlas, Brightness.dark) => atlasDark,
        (AppStyle.arcade, Brightness.light) => arcadeLight,
        (AppStyle.arcade, Brightness.dark) => arcadeDark,
      };

  @override
  FlagsPalette copyWith() => this;

  @override
  FlagsPalette lerp(FlagsPalette? other, double t) =>
      other == null || t < 0.5 ? this : other;
}

extension FlagsPaletteContext on BuildContext {
  FlagsPalette get palette =>
      Theme.of(this).extension<FlagsPalette>() ?? FlagsPalette.atlasLight;
}

/// Builds the Material theme for one look and brightness, so stock widgets
/// (app bars, switches, text fields, dialogs) match the custom screens.
ThemeData buildFlagsTheme(AppStyle style, Brightness brightness) {
  // The fonts are bundled (assets/google_fonts/ here and in shared_app_core);
  // the app promises to work without internet access.
  GoogleFonts.config.allowRuntimeFetching = false;
  final p = FlagsPalette.of(style, brightness);
  final scheme = ColorScheme(
    brightness: brightness,
    primary: p.primary,
    onPrimary: p.onPrimary,
    secondary: p.secondary,
    onSecondary: p.onSecondary,
    error: p.wrong,
    onError: p.onSecondary,
    surface: p.surface,
    onSurface: p.ink,
    onSurfaceVariant: p.muted,
    outline: p.line,
    outlineVariant: p.line,
    surfaceContainerHighest: p.surface2,
  );
  TextStyle t(double size, FontWeight w) => p.body(size, weight: w);
  final textTheme = TextTheme(
    displayLarge: p.display(34),
    displayMedium: p.display(28),
    displaySmall: p.display(24),
    headlineMedium: p.display(22),
    titleLarge: p.isArcade ? p.display(18) : p.display(20),
    titleMedium: t(16, FontWeight.w600),
    titleSmall: t(14, FontWeight.w600),
    bodyLarge: t(16, FontWeight.w400),
    bodyMedium: t(14, FontWeight.w400),
    bodySmall: p.body(12, color: p.muted),
    labelLarge: t(15, FontWeight.w700),
    labelMedium: t(12, FontWeight.w600),
  );
  final buttonShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(p.buttonRadius),
  );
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
        foregroundColor: p.isArcade ? p.ink : p.primary,
        side: BorderSide(color: p.isArcade ? p.line : p.primary, width: 2),
        minimumSize: const Size(64, 52),
        shape: buttonShape,
        textStyle: textTheme.labelLarge,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: p.isArcade ? p.ink : p.primary,
        textStyle: textTheme.labelLarge,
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
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(p.radius),
        borderSide: BorderSide(color: p.line, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(p.radius),
        borderSide: BorderSide(color: p.line, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(p.radius),
        borderSide: BorderSide(color: p.primary, width: 2),
      ),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: p.primary,
      linearTrackColor: p.line,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: p.surface,
      selectedColor: p.primary,
      side: BorderSide(color: p.line),
      labelStyle: textTheme.labelMedium,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: p.muted,
      textColor: p.ink,
    ),
    iconTheme: IconThemeData(color: p.ink),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: p.ink,
      contentTextStyle: p.body(14, color: p.bg),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

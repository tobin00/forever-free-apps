import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';

/// The look of the running screen's dial.
enum DialStyle { pulse, minimal, neon }

extension DialStyleLabel on DialStyle {
  String get label => switch (this) {
        DialStyle.pulse => 'Pulse',
        DialStyle.minimal => 'Minimal',
        DialStyle.neon => 'Neon',
      };
}

/// Colours for the running screen. Work and Rest always differ in wording
/// and icon as well as colour.
class DialPalette {
  final Color background;
  final Color onBackground;
  final Color muted;
  final Color track;
  final List<Color> work;
  final List<Color> rest;
  final bool glow;

  const DialPalette({
    required this.background,
    required this.onBackground,
    required this.muted,
    required this.track,
    required this.work,
    required this.rest,
    this.glow = false,
  });

  List<Color> colorsFor(Phase p) => p == Phase.work ? work : rest;

  static DialPalette of(DialStyle style, Brightness brightness) => switch (style) {
        DialStyle.pulse => const DialPalette(
            background: Color(0xFF10131C),
            onBackground: Color(0xFFF6F3EE),
            muted: Color(0xFFA3A9BA),
            track: Color(0xFF262B3A),
            work: [Color(0xFFFF6B4A), Color(0xFFFFB547)],
            rest: [Color(0xFF2EC4B6), Color(0xFF4D9DE0)],
          ),
        DialStyle.neon => const DialPalette(
            background: Color(0xFF07070F),
            onBackground: Color(0xFFFFFFFF),
            muted: Color(0xFF9C9CC8),
            track: Color(0xFF1C1C34),
            work: [Color(0xFFFF2E88), Color(0xFFFF7AC6)],
            rest: [Color(0xFF00E5FF), Color(0xFF7CF7FF)],
            glow: true,
          ),
        DialStyle.minimal => brightness == Brightness.dark
            ? const DialPalette(
                background: Color(0xFF000000),
                onBackground: Color(0xFFFFFFFF),
                muted: Color(0xFFB0B0B0),
                track: Color(0xFF2A2A2A),
                work: [Color(0xFFFFFFFF), Color(0xFFFFFFFF)],
                rest: [Color(0xFF8A8A8A), Color(0xFF8A8A8A)],
              )
            : const DialPalette(
                background: Color(0xFFFFFFFF),
                onBackground: Color(0xFF111111),
                muted: Color(0xFF5C5C5C),
                track: Color(0xFFE4E4E4),
                work: [Color(0xFF111111), Color(0xFF111111)],
                rest: [Color(0xFF8A8A8A), Color(0xFF8A8A8A)],
              ),
      };
}

/// Accent colours for Work and Rest on the editor screens.
const workAccent = Color(0xFFE8553A);
const restAccent = Color(0xFF1E9E93);

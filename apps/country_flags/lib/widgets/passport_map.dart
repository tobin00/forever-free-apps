import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/countries.dart';
import '../data/country_geo.dart';
import '../providers/progress_provider.dart';
import '../theme/flags_theme.dart';

/// The world as one dot per country, at its real place and sized by its area.
/// A dot fills with its continent's colour once that flag is mastered, so the
/// map fills in as the passport does.
class PassportMap extends StatelessWidget {
  final ProgressState progress;

  const PassportMap({super.key, required this.progress});

  /// The map's height for a given width (longitude 180°W–180°E, latitude
  /// 72°N–50°S).
  static double heightFor(double width) => width * 122 / 360;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final label = StringBuffer('World map of your passport: ');
    label.write([
      for (final r in regionOrder)
        '$r ${progress.masteredIn(r)} of ${CountriesData.byRegion(r).length}',
    ].join(', '));
    return Semantics(
      label: label.toString(),
      image: true,
      child: LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return CustomPaint(
          size: Size(w, heightFor(w)),
          painter: _MapPainter(progress, p),
        );
      }),
    );
  }
}

const regionOrder = ['Europe', 'Africa', 'Asia', 'Americas', 'Oceania'];

class _MapPainter extends CustomPainter {
  final ProgressState progress;
  final FlagsPalette p;

  _MapPainter(this.progress, this.p);

  // Biggest first, so small countries stay visible on top of their
  // neighbours.
  static final List<String> _order = [
    for (final c in CountriesData.all) c.isoCode,
  ]..sort((a, b) =>
      (countryGeo[b]?.areaKm2 ?? 0).compareTo(countryGeo[a]?.areaKm2 ?? 0));

  static final Map<String, String> _region = {
    for (final c in CountriesData.all) c.isoCode: c.region,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 324;
    final glow = p.isArcade
        ? (Paint()..maskFilter = MaskFilter.blur(BlurStyle.normal, 3 * scale))
        : null;
    final paint = Paint()..isAntiAlias = true;
    for (final iso in _order) {
      final g = countryGeo[iso];
      if (g == null) continue;
      final x = (g.lon + 180) / 360 * size.width;
      final y = (72 - g.lat) / 122 * size.height;
      final r = max(1.7, 1.3 + sqrt(g.areaKm2) / 560) * scale;
      final mastered = progress.isMastered(iso);
      final color = mastered ? p.regionColor(_region[iso]!) : p.dot;
      if (mastered && glow != null) {
        glow.color = color.withValues(alpha: 0.6);
        canvas.drawCircle(Offset(x, y), r + 1.5 * scale, glow);
      }
      paint.color = color;
      canvas.drawCircle(Offset(x, y), r, paint);
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) =>
      old.progress != progress || old.p != p;
}

/// "■ Europe 31/45" for each continent.
class RegionLegend extends StatelessWidget {
  final ProgressState progress;
  const RegionLegend({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final r in regionOrder)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: p.regionColor(r),
                  borderRadius: BorderRadius.circular(p.isArcade ? 5 : 2),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                p.isArcade
                    ? '${r.toUpperCase()} ${progress.masteredIn(r)}/${CountriesData.byRegion(r).length}'
                    : '$r ${progress.masteredIn(r)}/${CountriesData.byRegion(r).length}',
                style: p.body(12,
                    color: p.muted,
                    weight: p.isArcade ? FontWeight.w700 : FontWeight.w500),
              ),
            ],
          ),
      ],
    );
  }
}

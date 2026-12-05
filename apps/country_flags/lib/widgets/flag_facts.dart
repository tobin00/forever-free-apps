import 'package:material_ui/material_ui.dart';

import '../data/flag_history.dart';
import '../models/country.dart';
import '../theme/flags_theme.dart';

/// Everything we know about a country's flag: capital, year adopted, the
/// story, what the colours and symbols mean, and a fun fact. Used on the back
/// of a flashcard and on the flag page.
class FlagFacts extends StatelessWidget {
  final Country country;
  final FlagHistory? history;

  /// Show the country's name as a heading (the flag page has its own).
  final bool showName;

  const FlagFacts({
    super.key,
    required this.country,
    required this.history,
    this.showName = true,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final h = history;
    final children = <Widget>[
      Text(country.region.toUpperCase(), style: p.eyebrow()),
      if (showName) ...[
        const SizedBox(height: 4),
        Text(p.isArcade ? country.name.toUpperCase() : country.name, style: p.display(p.isArcade ? 26 : 34)),
      ],
    ];
    if (h == null || h.story.isEmpty) {
      children.addAll([
        const SizedBox(height: 12),
        Text('The story of this flag is coming in a future update.',
            style: p.body(15, color: p.muted)),
      ]);
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
    }

    Widget fact(String label, String value) => Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: '$label  ', style: p.body(15, weight: FontWeight.w700)),
            TextSpan(text: value, style: p.body(15)),
          ])),
        );

    Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 6),
          child: Text(title.toUpperCase(), style: p.eyebrow()),
        );

    children.add(const SizedBox(height: 8));
    if (h.capital != null) children.add(fact('Capital', h.capital!));
    if (h.adopted.isNotEmpty) children.add(fact('Flag adopted', h.adopted));
    children.add(const SizedBox(height: 12));
    children.add(Text(h.story, style: p.body(15, height: 1.55)));

    if (h.colours.isNotEmpty) {
      children.add(section('The colours'));
      for (final c in h.colours) {
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 18,
                height: 18,
                margin: const EdgeInsets.only(top: 2, right: 10),
                decoration: BoxDecoration(
                  color: c.argb == null ? p.surface2 : Color(c.argb!),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: p.line),
                ),
              ),
              Expanded(
                child: Text.rich(TextSpan(children: [
                  TextSpan(text: '${c.name}: ', style: p.body(14, weight: FontWeight.w700)),
                  TextSpan(text: c.meaning, style: p.body(14)),
                ])),
              ),
            ],
          ),
        ));
      }
    }

    if (h.symbols.isNotEmpty) {
      children.add(section('The symbols'));
      for (final s in h.symbols) {
        children.add(Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text.rich(TextSpan(children: [
            TextSpan(text: '${s.name}: ', style: p.body(14, weight: FontWeight.w700)),
            TextSpan(text: s.meaning, style: p.body(14)),
          ])),
        ));
      }
    }

    if (h.funFact != null) {
      children.add(const SizedBox(height: 10));
      children.add(Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.surface2,
          borderRadius: BorderRadius.circular(p.radius),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.lightbulb_outline, size: 20, color: p.highlight),
            const SizedBox(width: 8),
            Expanded(child: Text(h.funFact!, style: p.body(14))),
          ],
        ),
      ));
    }

    if (h.disputed != null) {
      children.add(const SizedBox(height: 10));
      children.add(Text('Note: ${h.disputed!}', style: p.body(12, color: p.muted)));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
  }
}

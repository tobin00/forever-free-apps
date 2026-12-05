import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/countries.dart';
import '../models/custom_quiz_config.dart';
import '../providers/multiple_choice_quiz_provider.dart';
import '../theme/flags_theme.dart';
import '../widgets/ui.dart';

class CustomQuizConfigScreen extends ConsumerStatefulWidget {
  const CustomQuizConfigScreen({super.key});

  @override
  ConsumerState<CustomQuizConfigScreen> createState() =>
      _CustomQuizConfigScreenState();
}

class _CustomQuizConfigScreenState
    extends ConsumerState<CustomQuizConfigScreen> {
  late CustomQuizConfig _config;

  static const _regions = [
    'Africa',
    'Americas',
    'Asia',
    'Europe',
    'Oceania',
  ];

  @override
  void initState() {
    super.initState();
    _config = ref.read(customQuizConfigProvider);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    // Effective pool size for showing question count options
    final poolSize = _config.region != null
        ? CountriesData.byRegion(_config.region!).length
        : CountriesData.all.length;

    Widget chips<T>(List<(T, String)> options, T selected, void Function(T) onSelect) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (value, label) in options)
              ChoiceChip(
                label: Text(label),
                selected: value == selected,
                onSelected: (_) => setState(() => onSelect(value)),
                selectedColor: p.primary,
                backgroundColor: p.surface,
                side: BorderSide(color: value == selected ? p.primary : p.line, width: 1.5),
                labelStyle: p.body(14,
                    color: value == selected ? p.onPrimary : p.ink, weight: FontWeight.w600),
                checkmarkColor: p.onPrimary,
              ),
          ],
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(p.isArcade ? 'CUSTOM QUIZ' : 'Custom quiz'),
        leading: const BackButton(),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              children: [
                PageWidth(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SectionCard(
                        title: 'Region',
                        child: chips<String?>(
                          [
                            (null, 'All regions (${CountriesData.all.length})'),
                            for (final r in _regions) (r, '$r (${CountriesData.byRegion(r).length})'),
                          ],
                          _config.region,
                          (r) => _config = _config.copyWith(region: r, clearRegion: r == null),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SectionCard(
                        title: 'How many flags',
                        child: chips<int?>(
                          [
                            for (final n in [10, 20, 50, 100])
                              if (n < poolSize) (n, '$n'),
                            (null, 'All ($poolSize)'),
                          ],
                          _config.countryCount,
                          (n) => _config = _config.copyWith(countryCount: n, clearCountryCount: n == null),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SectionCard(
                        title: 'Quiz style',
                        child: chips<QuizDirection>(
                          const [
                            (QuizDirection.flagToName, 'Flag to name'),
                            (QuizDirection.nameToFlag, 'Name to flag'),
                            (QuizDirection.random, 'Mixed'),
                          ],
                          _config.direction,
                          (d) => _config = _config.copyWith(direction: d),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SectionCard(
                        title: 'Keep going',
                        child: Material(
                          type: MaterialType.transparency,
                          child: SwitchListTile.adaptive(
                            value: _config.loopForever,
                            onChanged: (v) => setState(() => _config = _config.copyWith(loopForever: v)),
                            title: Text('Never-ending quiz', style: p.body(15, weight: FontWeight.w600)),
                            subtitle: Text('Reshuffles after each round. Use X to stop.',
                                style: p.body(13, color: p.muted)),
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: BigButton(label: 'Start quiz', onPressed: _startQuiz),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _startQuiz() {
    ref.read(customQuizConfigProvider.notifier).update(_config);
    ref.invalidate(customQuizProvider);
    context.go('/custom-quiz', extra: _config);
  }
}

// ── Section card ──────────────────────────────────────────────────────────────

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Panel(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(header: true, child: Text(title.toUpperCase(), style: p.eyebrow())),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

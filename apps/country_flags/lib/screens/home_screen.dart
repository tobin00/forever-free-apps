import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/countries.dart';
import '../models/custom_quiz_config.dart';
import '../models/mc_quiz_state.dart';
import '../providers/flashcard_provider.dart';
import '../providers/mistakes_provider.dart';
import '../providers/multiple_choice_quiz_provider.dart';
import '../providers/progress_provider.dart';
import '../providers/saved_quiz.dart';
import '../providers/typing_quiz_provider.dart';
import '../theme/flags_theme.dart';
import '../widgets/passport_map.dart';
import '../widgets/ui.dart';

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          // Two columns only when there is width to spare; a portrait tablet
          // reads better as one roomy column.
          final wide = c.maxWidth >= 760 && c.maxWidth > c.maxHeight * 0.85;
          final header = _Header();
          const passport = _PassportCard();
          const daily = _DailyCard();
          const tiles = _ModeTiles();
          if (!wide) {
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
              children: [
                PageWidth(
                  maxWidth: c.maxWidth >= 760 ? 720 : 640,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      header,
                      const SizedBox(height: 14),
                      passport,
                      const SizedBox(height: 14),
                      daily,
                      const SizedBox(height: 14),
                      tiles,
                    ],
                  ),
                ),
              ],
            );
          }
          // Tablets and landscape: the passport on the left, play on the right.
          return ListView(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
            children: [
              PageWidth(
                maxWidth: 1180,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    header,
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(flex: 5, child: passport),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: const [daily, SizedBox(height: 16), tiles],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
      backgroundColor: p.bg,
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('FOREVER FREE', style: p.eyebrow()),
              const SizedBox(height: 2),
              Semantics(
                header: true,
                child: Text(
                  p.isArcade ? 'FLAGS OF THE WORLD' : 'Flags of the World',
                  style: p.display(p.isArcade ? 22 : 28,
                      color: p.isArcade ? p.highlight : p.ink),
                ),
              ),
            ],
          ),
        ),
        RoundIconButton(
          icon: Icons.settings_outlined,
          label: 'Settings',
          onPressed: () => context.push('/settings'),
        ),
        const SizedBox(width: 4),
        RoundIconButton(
          icon: Icons.info_outline,
          label: 'About',
          onPressed: () => context.push('/about'),
        ),
      ],
    );
  }
}

class _PassportCard extends ConsumerWidget {
  const _PassportCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final progress = ref.watch(progressProvider);
    final now = clock();
    final streak = progress.currentDayStreak(now);
    final recent = progress.recentStamps(now);
    final total = CountriesData.all.length;
    final names = {for (final c in CountriesData.all) c.isoCode: c.name};

    final count = Wrap(
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 8,
      children: [
        Text('${progress.masteredCount}',
            style: p.display(p.isArcade ? 52 : 34, color: p.isArcade ? p.right : p.ink)),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Text('/ $total',
              style: p.isArcade
                  ? p.body(15, color: p.muted, weight: FontWeight.w700)
                  : p.display(22, color: p.muted, weight: FontWeight.w600)),
        ),
      ],
    );

    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FLAG PASSPORT', style: p.eyebrow()),
                    count,
                    Text('flags mastered', style: p.body(13, color: p.muted)),
                  ],
                ),
              ),
              if (streak > 0) _StreakBadge(days: streak),
            ],
          ),
          const SizedBox(height: 14),
          PassportMap(progress: progress),
          const SizedBox(height: 12),
          RegionLegend(progress: progress),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: p.line, width: 1.5)),
            ),
            child: recent.isEmpty
                ? Text(
                    'Get a flag right $masteryStreak times in a row, in different quizzes, to stamp it in your passport.',
                    style: p.body(13, color: p.muted),
                  )
                : Row(
                    children: [
                      for (final (i, iso) in recent.take(3).indexed) ...[
                        FlagStamp(
                          isoCode: iso,
                          name: names[iso] ?? iso,
                          angle: [-0.09, 0.07, -0.035][i],
                        ),
                        const SizedBox(width: 8),
                      ],
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          recent.length == 1
                              ? '1 new stamp this week'
                              : '${recent.length} new stamps this week',
                          style: p.body(13, color: p.muted),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  final int days;
  const _StreakBadge({required this.days});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = p.highlight;
    return Semantics(
      label: '$days-day streak',
      child: ExcludeSemantics(
        child: Transform.rotate(
          angle: p.isArcade ? 0 : -0.05,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              border: Border.all(color: c, width: 2),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.local_fire_department_outlined, size: 18, color: c),
                const SizedBox(width: 4),
                Text('$days-day streak', style: p.body(13, color: c, weight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyCard extends ConsumerWidget {
  const _DailyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final progress = ref.watch(progressProvider);
    final now = clock();
    final done = progress.dailyDoneOn(now);
    final date = '${_months[now.month - 1]} ${now.day}';

    void start() {
      ref.invalidate(dailyQuizProvider);
      context.push('/daily');
    }

    final fg = p.isArcade ? p.ink : p.onPrimary;
    final sub = p.isArcade ? p.muted : p.onPrimary.withValues(alpha: 0.85);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          p.isArcade ? 'DAILY ROUND · ${date.toUpperCase()}' : 'DAILY JOURNEY · ${date.toUpperCase()}',
          style: p.eyebrow(color: sub),
        ),
        const SizedBox(height: 4),
        Text(
          p.isArcade ? '$dailyCount FLAGS' : '$dailyCount flags, new every day',
          style: p.display(p.isArcade ? 22 : 21, color: fg),
        ),
        const SizedBox(height: 4),
        Text(
          done
              ? 'Done today: ${progress.dailyRight} of ${progress.dailyTotal}. A new set tomorrow.'
              : 'A fresh set each day · works offline',
          style: p.body(13, color: sub),
        ),
      ],
    );
    final button = FilledButton(
      onPressed: start,
      style: FilledButton.styleFrom(
        backgroundColor: p.isArcade ? p.primary : p.onPrimary,
        foregroundColor: p.isArcade ? p.onPrimary : p.primary,
        minimumSize: const Size(88, 52),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(p.isArcade ? 14 : 999)),
      ),
      child: Text(
        done ? (p.isArcade ? 'AGAIN' : 'Again') : (p.isArcade ? 'PLAY' : 'Start'),
        style: p.isArcade
            ? p.display(17, color: p.onPrimary)
            : p.body(16, weight: FontWeight.w700, color: p.primary),
      ),
    );

    return Semantics(
      container: true,
      child: Panel(
        color: p.isArcade ? p.surface : p.primary,
        borderColor: p.isArcade ? p.primary : p.primary,
        borderWidth: p.isArcade ? 2 : 1.5,
        glow: p.isArcade,
        child: LayoutBuilder(builder: (context, c) {
          // Side by side when there is room; stacked on narrow screens or
          // with very large text, so nothing is cut off.
          final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
          if (c.maxWidth < 300 || scale > 1.35) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [text, const SizedBox(height: 12), button],
            );
          }
          return Row(children: [Expanded(child: text), const SizedBox(width: 12), button]);
        }),
      ),
    );
  }
}

class _ModeTiles extends ConsumerWidget {
  const _ModeTiles();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final mistakes = ref.watch(mistakesProvider).length;
    final big = _Tile(
      icon: Icons.style_outlined,
      label: 'Flashcards',
      subtitle: 'Flip through all 197 and learn the story of each flag',
      big: true,
      onTap: () => _startOrResume(
        context,
        saveKey: SavedQuizStore.flashcards,
        describe: (j) {
          final s = FlashcardState.fromJson(j);
          return 'You know ${s.knew} of ${s.total} flags so far.';
        },
        fresh: () {
          ref.invalidate(flashcardProvider);
          context.push('/flashcards');
        },
        resume: (j) {
          ref.invalidate(flashcardProvider);
          ref.read(flashcardProvider.notifier).restore(FlashcardState.fromJson(j));
          context.push('/flashcards');
        },
      ),
    );
    final mc = _Tile(
      icon: Icons.grid_view_rounded,
      label: 'Multiple choice',
      subtitle: 'Pick from four',
      accent: p.regions['Europe'],
      onTap: () => _startOrResumeMC(context, ref,
          provider: multipleChoiceQuizProvider,
          saveKey: SavedQuizStore.multipleChoice,
          route: '/multiple-choice'),
    );
    final typing = _Tile(
      icon: Icons.keyboard_outlined,
      label: 'Typing',
      subtitle: 'Name it from memory',
      accent: p.regions['Africa'],
      onTap: () => _startOrResume(
        context,
        saveKey: SavedQuizStore.typing,
        describe: (j) {
          final s = TypingQuizState.fromJson(j);
          return _describeRound(s.answeredCount, s.total, s.rightCount, s.wrongCount);
        },
        fresh: () {
          ref.invalidate(typingQuizProvider);
          context.push('/typing');
        },
        resume: (j) {
          ref.invalidate(typingQuizProvider);
          ref.read(typingQuizProvider.notifier).restore(TypingQuizState.fromJson(j));
          context.push('/typing');
        },
      ),
    );
    final others = <Widget>[
      _Tile(
        icon: Icons.compare_outlined,
        label: 'Tricky flags',
        subtitle: 'Look-alike pairs',
        accent: p.regions['Asia'],
        onTap: () => _startOrResumeMC(context, ref,
            provider: trickyFlagsQuizProvider,
            saveKey: SavedQuizStore.trickyFlags,
            route: '/tricky-flags'),
      ),
      _Tile(
        icon: Icons.replay_rounded,
        label: 'Mistakes',
        subtitle: mistakes == 0
            ? 'Nothing to review yet'
            : '$mistakes to review',
        accent: p.regions['Americas'],
        onTap: mistakes == 0
            ? null
            : () => _startOrResumeMC(context, ref,
                provider: mistakesQuizProvider,
                saveKey: SavedQuizStore.mistakes,
                route: '/mistakes'),
      ),
      _Tile(
        icon: Icons.tune_rounded,
        label: 'Custom',
        subtitle: 'Make your own rules',
        accent: p.regions['Oceania'],
        onTap: () => _startOrResume(
          context,
          saveKey: SavedQuizStore.custom,
          describe: (j) {
            final s = MCQuizState.fromJson(j);
            return _describeRound(s.answeredCount, s.total, s.rightCount, s.wrongCount);
          },
          fresh: () => context.push('/custom-config'),
          resume: (j) {
            final config = CustomQuizConfig.fromJson(
                (j['config'] as Map?)?.cast<String, dynamic>() ?? const {});
            final saved = MCQuizState.fromJson(j);
            ref.read(customQuizConfigProvider.notifier).update(config);
            ref.invalidate(customQuizProvider);
            ref.read(customQuizProvider.notifier).restore(saved);
            context.push('/custom-quiz', extra: config);
          },
        ),
      ),
      _Tile(
        icon: Icons.public_rounded,
        label: 'All flags',
        subtitle: 'Browse A to Z',
        accent: p.regions['Europe'],
        onTap: () => context.push('/reference'),
      ),
    ];
    const gap = SizedBox(width: 10, height: 10);
    Widget pair(Widget a, Widget b) => IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [Expanded(child: a), gap, Expanded(child: b)],
          ),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: big),
              gap,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [Expanded(child: mc), gap, Expanded(child: typing)],
                ),
              ),
            ],
          ),
        ),
        for (var i = 0; i < others.length; i += 2) ...[
          gap,
          i + 1 < others.length ? pair(others[i], others[i + 1]) : others[i],
        ],
      ],
    );
  }
}

String _describeRound(int answered, int total, int right, int wrong) =>
    'You have answered $answered of $total: $right right and $wrong wrong.';

/// Starts a multiple-choice round, offering to resume a saved one first.
void _startOrResumeMC(
  BuildContext context,
  WidgetRef ref, {
  required NotifierProvider<MCQuizNotifier, MCQuizState> provider,
  required String saveKey,
  required String route,
}) =>
    _startOrResume(
      context,
      saveKey: saveKey,
      describe: (j) {
        final s = MCQuizState.fromJson(j);
        return _describeRound(s.answeredCount, s.total, s.rightCount, s.wrongCount);
      },
      fresh: () {
        ref.invalidate(provider);
        context.push(route);
      },
      resume: (j) {
        ref.invalidate(provider);
        ref.read(provider.notifier).restore(MCQuizState.fromJson(j));
        context.push(route);
      },
    );

/// If a round of this mode was left unfinished, asks whether to resume it or
/// start from the beginning; otherwise starts straight away. A save that no
/// longer reads (for example after the country list changed) is dropped.
Future<void> _startOrResume(
  BuildContext context, {
  required String saveKey,
  required String Function(Map<String, dynamic> saved) describe,
  required VoidCallback fresh,
  required void Function(Map<String, dynamic> saved) resume,
}) async {
  final saved = await SavedQuizStore.load(saveKey);
  if (!context.mounted) return;
  String? summary;
  if (saved != null) {
    try {
      summary = describe(saved);
    } catch (_) {
      await SavedQuizStore.clear(saveKey);
      if (!context.mounted) return;
    }
  }
  if (saved == null || summary == null) {
    fresh();
    return;
  }
  final choice = await showDialog<bool>(
    context: context,
    builder: (context) {
      final p = context.palette;
      return AlertDialog(
        title: Text('Pick up where you left off?', style: p.display(20)),
        content: Text(summary!, style: p.body(15, height: 1.45)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Start from beginning'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Resume'),
          ),
        ],
      );
    },
  );
  if (!context.mounted || choice == null) return;
  if (choice) {
    resume(saved);
  } else {
    await SavedQuizStore.clear(saveKey);
    if (context.mounted) fresh();
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final VoidCallback? onTap;
  final bool big;
  final Color? accent;

  const _Tile({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.onTap,
    this.big = false,
    this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final enabled = onTap != null;
    final bg = big && !p.isArcade ? p.secondary : p.surface;
    final fg = big && !p.isArcade ? p.onSecondary : p.ink;
    final iconColor = big
        ? (p.isArcade ? p.secondary : p.onSecondary)
        : (p.isArcade ? (accent ?? p.primary) : p.ink);
    final radius = BorderRadius.circular(p.radius);
    final side = BorderSide(
      color: big && !p.isArcade ? p.secondary : p.line,
      width: 1.5,
    );
    final topAccent = p.isArcade ? (big ? p.secondary : accent ?? p.primary) : null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(borderRadius: radius, side: side),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            decoration: topAccent == null
                ? null
                : BoxDecoration(border: Border(top: BorderSide(color: topAccent, width: 4))),
            constraints: BoxConstraints(minHeight: big ? 180 : 88),
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: iconColor, size: big ? 32 : 24),
                SizedBox(height: big ? 24 : 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: big
                            ? p.display(p.isArcade ? 17 : 21, color: fg)
                            : p.body(15, color: fg, weight: FontWeight.w700, height: 1.25)),
                    const SizedBox(height: 2),
                    Text(subtitle,
                        style: p.body(12,
                            color: big && !p.isArcade ? fg.withValues(alpha: 0.9) : p.muted,
                            height: 1.35)),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

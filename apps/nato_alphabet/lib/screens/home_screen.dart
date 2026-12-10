import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../app.dart';
import '../data/nato_alphabet.dart';
import '../providers/progress_provider.dart';
import '../providers/rounds.dart';
import '../providers/word_quiz_provider.dart';
import '../theme/notes_theme.dart';
import '../widgets/ui.dart';

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(builder: (context, c) {
          // Two columns only when there is width to spare; a portrait tablet
          // reads better as one roomy column.
          final wide = c.maxWidth >= 760 && c.maxWidth > c.maxHeight * 0.85;
          const header = _Header();
          const streak = _StreakCard();
          const known = _KnownCard();
          const daily = _DailyCard();
          const tiles = _ModeTiles();
          final footer = Padding(
            padding: const EdgeInsets.only(top: 18),
            child: Text(
              'Free forever · no ads · works offline',
              textAlign: TextAlign.center,
              style: context.palette.body(13, color: context.palette.muted),
            ),
          );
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
                      streak,
                      const SizedBox(height: 14),
                      known,
                      const SizedBox(height: 14),
                      daily,
                      const SizedBox(height: 14),
                      tiles,
                      footer,
                    ],
                  ),
                ),
              ],
            );
          }
          // Tablets and landscape: progress on the left, play on the right.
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
                        const Expanded(
                          flex: 5,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [streak, SizedBox(height: 16), known],
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          flex: 6,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              daily,
                              const SizedBox(height: 16),
                              tiles,
                              footer
                            ],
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
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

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
                  header: true, child: Text(appName, style: p.display(28))),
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

class _StreakCard extends ConsumerWidget {
  const _StreakCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final progress = ref.watch(progressProvider);
    final now = clock();
    final streak = progress.currentDayStreak(now);
    final today = DateTime(now.year, now.month, now.day);
    final days = [
      for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))
    ];
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.local_fire_department_outlined,
                  color: p.highlight, size: 26),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  streak == 0 ? 'Start a streak today' : '$streak-day streak',
                  style: p.display(22),
                ),
              ),
              if (progress.bestDayStreak > 0) ...[
                const SizedBox(width: 8),
                Text('Best: ${progress.bestDayStreak}',
                    style: p.body(13, color: p.muted)),
              ],
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final d in days)
                Expanded(
                    child: _DayDot(
                        day: d,
                        played: progress.playedOn(d),
                        isToday: d == today)),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayDot extends StatelessWidget {
  final DateTime day;
  final bool played;
  final bool isToday;

  const _DayDot(
      {required this.day, required this.played, required this.isToday});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final name = _weekdays[day.weekday - 1];
    return Semantics(
      label:
          '$name: ${played ? 'practiced' : 'not practiced'}${isToday ? ', today' : ''}',
      excludeSemantics: true,
      child: Column(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: played ? p.highlight : null,
              shape: BoxShape.circle,
              border: played
                  ? null
                  : Border.all(color: isToday ? p.primary : p.line, width: 2),
            ),
            child:
                played ? Icon(Icons.check, size: 18, color: p.surface) : null,
          ),
          const SizedBox(height: 4),
          Text(
            name.substring(0, 1),
            style: p.body(12,
                color: isToday ? p.ink : p.muted,
                weight: isToday ? FontWeight.w700 : FontWeight.w400),
            textScaler:
                MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
          ),
        ],
      ),
    );
  }
}

class _KnownCard extends ConsumerWidget {
  const _KnownCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final progress = ref.watch(progressProvider);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text('Letters you know', style: p.display(22)),
              Semantics(
                label: '${progress.knownCount} of 26 known',
                excludeSemantics: true,
                child: Text('${progress.knownCount} / 26',
                    style: p.display(22, color: p.primary)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(builder: (context, c) {
            final columns = c.maxWidth >= 520 ? 13 : 9;
            const gap = 6.0;
            final w = (c.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final e in NatoData.entries)
                  SizedBox(
                      width: w,
                      child: _LetterTile(
                          letter: e.letter, known: progress.isKnown(e.letter))),
              ],
            );
          }),
          const SizedBox(height: 12),
          Text(
            'A letter counts as known after you get it right $knownStreak times in a row. Saved on this phone only.',
            style: p.body(13, color: p.muted),
          ),
        ],
      ),
    );
  }
}

class _LetterTile extends StatelessWidget {
  final String letter;
  final bool known;

  const _LetterTile({required this.letter, required this.known});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: '$letter, ${known ? 'known' : 'still learning'}',
      excludeSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: known ? p.primary : null,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: known ? p.primary : p.line, width: 1.5),
            ),
            child: Text(
              letter,
              style: p.body(14,
                  weight: FontWeight.w700,
                  color: known ? p.onPrimary : p.muted),
              textScaler: TextScaler.noScaling,
            ),
          ),
          if (known)
            Positioned(
              right: -3,
              top: -4,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                    color: p.highlight,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.surface, width: 1.5)),
                child: Icon(Icons.check, size: 9, color: p.surface),
              ),
            ),
        ],
      ),
    );
  }
}

class _DailyCard extends ConsumerWidget {
  const _DailyCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final now = clock();
    final word = dailyWord(now);
    final done = ref.watch(progressProvider).dailyDoneOn(now);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text("TODAY'S WORD", style: p.eyebrow())),
              if (done) const RubberStamp('SPELLED'),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            label: "Today's word: $word",
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child:
                  Text(word, style: p.tape(30, bold: true, letterSpacing: 4)),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            done
                ? 'Spelled! A new word arrives tomorrow.'
                : 'The same word for everyone today, picked on your phone.',
            style: p.body(13, color: p.muted),
          ),
          const SizedBox(height: 12),
          BigButton(
            label: done ? 'Spell it again' : 'Spell it',
            outlined: done,
            icon: Icons.arrow_forward,
            iconAfter: true,
            onPressed: () {
              ref.read(wordQuizProvider.notifier).startDaily(word);
              context.push('/word-quiz');
            },
          ),
        ],
      ),
    );
  }
}

class _ModeTiles extends StatelessWidget {
  const _ModeTiles();

  @override
  Widget build(BuildContext context) {
    const tiles = [
      _ModeTile(
        route: '/letter-quiz',
        icon: Icons.style_outlined,
        title: 'Flashcards',
        subtitle: 'One letter at a time: reveal, then next',
        filled: true,
      ),
      _ModeTile(
        route: '/word-quiz',
        icon: Icons.spellcheck,
        title: 'Spell a word',
        subtitle: 'Spell real words in code, letter by letter',
      ),
      _ModeTile(
        route: '/voice-quiz',
        icon: Icons.mic_none,
        title: 'Say it!',
        subtitle: 'Speak the code word',
      ),
      _ModeTile(
        route: '/reference',
        icon: Icons.menu_book_outlined,
        title: 'Learn A to Z',
        subtitle: 'All 26 code words, how to say them, and audio',
      ),
    ];
    return LayoutBuilder(builder: (context, c) {
      // Very narrow screens or very large text: one tile per row.
      final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
      if (c.maxWidth < 300 || c.maxWidth / scale < 260) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < tiles.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              tiles[i]
            ],
          ],
        );
      }
      Widget row(Widget a, Widget b) => IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: a),
                const SizedBox(width: 12),
                Expanded(child: b)
              ],
            ),
          );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          row(tiles[0], tiles[1]),
          const SizedBox(height: 12),
          row(tiles[2], tiles[3])
        ],
      );
    });
  }
}

class _ModeTile extends ConsumerWidget {
  final String route;
  final IconData icon;
  final String title;
  final String subtitle;
  final bool filled;

  const _ModeTile({
    required this.route,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.filled = false,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final fg = filled ? p.onPrimary : p.ink;
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: Material(
        color: filled ? p.primary : p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(p.radius),
          side: BorderSide(color: filled ? p.primary : p.line, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            freshRoundIfDone(ref, route);
            context.push(route);
          },
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(icon, color: filled ? p.onPrimary : p.primary),
                      const Spacer(),
                      Icon(Icons.arrow_forward, size: 20, color: fg),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: p.display(19, color: fg)),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: p.body(13,
                            color: filled
                                ? p.onPrimary.withValues(alpha: 0.88)
                                : p.muted,
                            height: 1.3),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

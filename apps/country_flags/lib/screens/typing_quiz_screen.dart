import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/mc_quiz_state.dart';
import '../models/quiz_result.dart';
import '../providers/typing_quiz_provider.dart';
import '../theme/flags_theme.dart';
import '../widgets/quiz_progress_header.dart';
import '../widgets/ui.dart';

class TypingQuizScreen extends ConsumerStatefulWidget {
  const TypingQuizScreen({super.key});

  @override
  ConsumerState<TypingQuizScreen> createState() => _TypingQuizScreenState();
}

class _TypingQuizScreenState extends ConsumerState<TypingQuizScreen>
    with SingleTickerProviderStateMixin {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _shakeAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _submit() {
    final input = _controller.text;
    if (input.trim().isEmpty) return;
    ref.read(typingQuizProvider.notifier).submit(input);
    final status = ref.read(typingQuizProvider).status;
    if (status == TypingAnswerStatus.soClose ||
        status == TypingAnswerStatus.wrong) {
      _shakeController.forward(from: 0);
    }
  }

  void _next() {
    _controller.clear();
    ref.read(typingQuizProvider.notifier).next();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(typingQuizProvider);
    final p = context.palette;

    QuizResult result(TypingQuizState s) => QuizResult(
          title: 'Typing',
          right: s.rightCount,
          wrong: s.wrongCount,
          bestStreak: s.bestStreak,
          misses: [for (final (iso, typed) in s.misses) Miss(iso, typed)],
          finished: s.isComplete,
          againRoute: '/typing',
          restart: (ref) {
            ref.read(typingQuizProvider.notifier).clearSaved();
            ref.invalidate(typingQuizProvider);
          },
        );

    ref.listen<TypingQuizState>(typingQuizProvider, (prev, next) {
      if (next.isComplete && !(prev?.isComplete ?? false)) {
        context.go('/quiz-results', extra: result(next));
      }
    });

    if (state.isComplete) return const Scaffold(body: SizedBox.shrink());

    final country = state.currentCountry;

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                PageWidth(
                  child: QuizProgressHeader(
                    currentIndex: state.currentIndex,
                    total: state.total,
                    answered: state.isAnswered,
                    streak: state.streak,
                    right: state.rightCount,
                    wrong: state.wrongCount,
                    onQuit: () => state.rightCount + state.wrongCount > 0
                        ? context.go('/quiz-results', extra: result(state))
                        : context.go('/'),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                    child: PageWidth(
                      maxWidth: 520,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            p.isArcade ? 'NAME THIS FLAG' : 'Name this flag',
                            textAlign: TextAlign.center,
                            style: p.isArcade ? p.eyebrow().copyWith(fontSize: 13) : p.display(22),
                          ),
                          const SizedBox(height: 16),
                          // ── Flag (with shake animation on wrong) ──────
                          AnimatedBuilder(
                            animation: _shakeAnim,
                            builder: (context, child) {
                              final t = _shakeAnim.value;
                              final offset = 12 * math.sin(t * math.pi * 6) * math.max(0, 1 - t);
                              return Transform.translate(offset: Offset(offset, 0), child: child);
                            },
                            child: Center(
                              child: LayoutBuilder(
                                builder: (context, c) => FramedFlag(
                                  isoCode: country.isoCode,
                                  width: (c.maxWidth - 40).clamp(160.0, 300.0),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 28),
                          TextField(
                            controller: _controller,
                            focusNode: _focusNode,
                            autofocus: true,
                            textCapitalization: TextCapitalization.words,
                            enabled: !state.isAnswered,
                            style: p.body(17, weight: FontWeight.w600),
                            onSubmitted: (_) {
                              if (!state.isAnswered) _submit();
                            },
                            decoration: const InputDecoration(
                              labelText: 'Country name',
                              hintText: 'Type the country name',
                            ),
                          ),
                          const SizedBox(height: 16),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            child: state.isAnswered
                                ? _FeedbackBanner(
                                    key: ValueKey(state.currentIndex),
                                    status: state.status,
                                    countryName: country.name,
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                PageWidth(
                  maxWidth: 520,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: state.isAnswered
                          ? BigButton(
                              key: const ValueKey('next'),
                              label: state.currentIndex + 1 >= state.total ? 'See results' : 'Next',
                              onPressed: _next,
                            )
                          : BigButton(
                              key: const ValueKey('submit'),
                              label: 'Check',
                              onPressed: _submit,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ── Feedback banner ───────────────────────────────────────────────────────────

class _FeedbackBanner extends StatelessWidget {
  final TypingAnswerStatus status;
  final String countryName;

  const _FeedbackBanner({
    super.key,
    required this.status,
    required this.countryName,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (icon, color, title, subtitle) = switch (status) {
      TypingAnswerStatus.correct => (Icons.check_circle_outline, p.right, 'Right!', 'That is $countryName.'),
      TypingAnswerStatus.soClose => (Icons.tips_and_updates_outlined, p.highlight, 'So close!', 'The answer is $countryName.'),
      _ => (Icons.cancel_outlined, p.wrong, 'Not quite', 'The answer is $countryName.'),
    };
    return Semantics(
      liveRegion: true,
      child: Panel(
        borderColor: color,
        color: Color.lerp(p.surface, color, 0.1),
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: p.body(16, color: color, weight: FontWeight.w700)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: p.body(15)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

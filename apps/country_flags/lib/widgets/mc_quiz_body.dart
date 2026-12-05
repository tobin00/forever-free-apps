import 'package:material_ui/material_ui.dart';

import '../models/country.dart';
import '../models/mc_quiz_state.dart';
import '../models/quiz_question.dart';
import '../theme/flags_theme.dart';
import 'answer_card.dart';
import 'celebration.dart';
import 'quiz_progress_header.dart';
import 'ui.dart';

/// Shared body widget for all multiple-choice quiz modes
/// (Multiple Choice, Mistakes, Tricky Flags, Custom, Daily).
///
/// Callers supply the state and callbacks; this widget owns no state.
class MCQuizBody extends StatelessWidget {
  final MCQuizState state;
  final void Function(String isoCode) onAnswer;
  final VoidCallback onNext;
  final VoidCallback onQuit;

  const MCQuizBody({
    super.key,
    required this.state,
    required this.onAnswer,
    required this.onNext,
    required this.onQuit,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final q = state.currentQuestion;
    final isLast = state.currentIndex + 1 >= state.total;

    final prompt = q.isFlagToName
        ? (p.isArcade ? 'WHICH COUNTRY IS THIS?' : 'Which country flies this flag?')
        : (p.isArcade ? 'WHICH FLAG IS' : 'Which flag belongs to');

    final question = q.isFlagToName
        ? _FlagPrompt(question: q, state: state)
        : Column(
            children: [
              Text(
                p.isArcade ? '${q.correct.name.toUpperCase()}?' : q.correct.name,
                textAlign: TextAlign.center,
                style: p.display(p.isArcade ? 30 : 30),
              ),
            ],
          );

    final options = q.isFlagToName
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, c) in q.options.indexed) ...[
                if (i > 0) const SizedBox(height: 10),
                AnswerCard(
                  country: c,
                  letter: 'ABCD'[i],
                  showFlag: false,
                  status: _status(c),
                  onTap: state.isAnswered ? null : () => onAnswer(c.isoCode),
                ),
              ],
            ],
          )
        : LayoutBuilder(builder: (context, box) {
            // Four flags in a 2 × 2 grid; each keeps the flag's 3:2 shape.
            final cell = (box.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (final (i, c) in q.options.indexed)
                  SizedBox(
                    width: cell,
                    child: AnswerCard(
                      country: c,
                      letter: 'ABCD'[i],
                      showFlag: true,
                      revealName: state.isAnswered,
                      status: _status(c),
                      onTap: state.isAnswered ? null : () => onAnswer(c.isoCode),
                    ),
                  ),
              ],
            );
          });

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
                    score: state.score,
                    combo: state.combo,
                    onQuit: onQuit,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: PageWidth(
                      maxWidth: 560,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            prompt,
                            textAlign: TextAlign.center,
                            style: p.isArcade
                                ? p.eyebrow().copyWith(fontSize: 13)
                                : p.display(22),
                          ),
                          const SizedBox(height: 14),
                          question,
                          const SizedBox(height: 20),
                          options,
                          const SizedBox(height: 16),
                          _Feedback(state: state),
                        ],
                      ),
                    ),
                  ),
                ),
                PageWidth(
                  maxWidth: 560,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: SizedBox(
                      width: double.infinity,
                      child: BigButton(
                        label: state.isAnswered
                            ? (isLast ? 'See results' : (p.isArcade ? 'Next' : 'Next stop'))
                            : 'Pick an answer',
                        onPressed: state.isAnswered ? onNext : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (state.answeredRight)
              Positioned.fill(child: Celebration(key: ValueKey(state.currentIndex))),
          ],
        ),
      ),
    );
  }

  AnswerCardStatus _status(Country country) {
    if (!state.isAnswered) return AnswerCardStatus.idle;
    final isCorrect = country.isoCode == state.currentQuestion.correct.isoCode;
    final isSelected = country.isoCode == state.selectedIsoCode;
    if (isSelected && isCorrect) return AnswerCardStatus.selectedCorrect;
    if (isSelected && !isCorrect) return AnswerCardStatus.selectedWrong;
    if (!isSelected && isCorrect) return AnswerCardStatus.revealedCorrect;
    return AnswerCardStatus.dimmed;
  }
}

/// The flag to name, in a postcard frame (Atlas) or a glowing card (Arcade),
/// with a stamp once answered.
class _FlagPrompt extends StatelessWidget {
  final QuizQuestion question;
  final MCQuizState state;
  const _FlagPrompt({required this.question, required this.state});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return LayoutBuilder(builder: (context, box) {
      final w = (box.maxWidth - 60).clamp(160.0, 320.0);
      final flag = FramedFlag(isoCode: question.correct.isoCode, width: w);
      final framed = p.isArcade
          ? Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: p.surface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: p.line, width: 1.5),
              ),
              child: flag,
            )
          : Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: const Alignment(-0.9, -0.7),
                  tileMode: TileMode.repeated,
                  colors: [p.secondary, p.secondary, p.surface, p.surface, p.primary, p.primary, p.surface, p.surface],
                  stops: const [0, .25, .25, .5, .5, .75, .75, 1],
                ),
              ),
              child: Container(
                color: p.surface,
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('POSTCARD FROM ${question.correct.region.toUpperCase()}', style: p.eyebrow()),
                    const SizedBox(height: 10),
                    flag,
                  ],
                ),
              ),
            );
      return Center(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            framed,
            if (state.isAnswered)
              Positioned(
                right: -6,
                bottom: -12,
                child: _AnswerStamp(right: state.answeredRight),
              ),
          ],
        ),
      );
    });
  }
}

class _AnswerStamp extends StatelessWidget {
  final bool right;
  const _AnswerStamp({required this.right});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final c = right ? p.right : p.wrong;
    final label = right ? 'CORRECT' : 'NOT QUITE';
    final stamp = Transform.rotate(
      angle: p.isArcade ? 0 : -0.2,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: p.surface,
          border: Border.all(color: c, width: 3),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(right ? Icons.check : Icons.close, size: 16, color: c),
            const SizedBox(width: 4),
            Text(label, style: p.isArcade ? p.display(13, color: c) : p.display(14, color: c)),
          ],
        ),
      ),
    );
    if (MediaQuery.of(context).disableAnimations) return ExcludeSemantics(child: stamp);
    return ExcludeSemantics(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeOutBack,
        builder: (context, t, child) => Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.scale(scale: 2 - t, child: child),
        ),
        child: stamp,
      ),
    );
  }
}

/// One line saying what happened, read out by screen readers.
class _Feedback extends StatelessWidget {
  final MCQuizState state;
  const _Feedback({required this.state});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    if (!state.isAnswered) return const SizedBox.shrink();
    final q = state.currentQuestion;
    final picked = q.options.firstWhere((c) => c.isoCode == state.selectedIsoCode);
    final children = <Widget>[];
    if (p.isArcade) {
      children.add(Text(
        state.answeredRight ? '+${state.lastPoints}' : 'MISS',
        textAlign: TextAlign.center,
        style: p.display(34, color: state.answeredRight ? p.right : p.wrong),
      ));
      children.add(const SizedBox(height: 4));
    }
    final message = state.answeredRight
        ? (q.isFlagToName
            ? 'Right! That is the flag of ${q.correct.name}.'
            : 'Right! That is the flag of ${q.correct.name}.')
        : (q.isFlagToName
            ? 'Not quite. That is ${q.correct.name}, not ${picked.name}.'
            : 'Not quite. You picked the flag of ${picked.name}.');
    children.add(Text(
      message,
      textAlign: TextAlign.center,
      style: p.body(15, height: 1.45),
    ));
    if (state.justMastered) {
      children.add(const SizedBox(height: 10));
      children.add(Panel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        borderColor: p.highlight,
        child: Row(
          children: [
            Icon(Icons.verified_outlined, color: p.highlight),
            const SizedBox(width: 10),
            Expanded(
              child: Text('New stamp! ${q.correct.name} is in your passport.',
                  style: p.body(14, weight: FontWeight.w600)),
            ),
          ],
        ),
      ));
    }
    return Semantics(
      liveRegion: true,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
    );
  }
}

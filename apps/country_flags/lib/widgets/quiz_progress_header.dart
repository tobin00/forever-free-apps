import 'package:material_ui/material_ui.dart';

import '../theme/flags_theme.dart';
import 'ui.dart';

/// Top bar used by the quiz screens: quit, where you are in the round, and
/// the run of right answers (Atlas) or score and combo (Arcade).
class QuizProgressHeader extends StatelessWidget {
  final int currentIndex;
  final int total;
  final bool answered;
  final int streak;
  final int score;
  final int combo;
  final VoidCallback onQuit;

  const QuizProgressHeader({
    super.key,
    required this.currentIndex,
    required this.total,
    required this.onQuit,
    this.answered = false,
    this.streak = 0,
    this.score = 0,
    this.combo = 1,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final done = currentIndex + (answered ? 1 : 0);
    final position = '${currentIndex + 1} of $total';

    final progress = total <= 20
        ? Row(
            children: [
              for (var i = 0; i < total; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(
                  child: Container(
                    height: 5,
                    decoration: BoxDecoration(
                      color: i < done
                          ? p.primary
                          : i == currentIndex
                              ? p.secondary
                              : p.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ],
            ],
          )
        : ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : done / total,
              minHeight: 5,
              color: p.primary,
              backgroundColor: p.line,
            ),
          );

    final middle = Semantics(
      label: 'Question $position',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              p.isArcade ? 'ROUND $position'.toUpperCase() : 'Question $position',
              style: p.isArcade ? p.eyebrow() : p.body(13, color: p.muted, weight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            progress,
          ],
        ),
      ),
    );

    final trailing = <Widget>[const SizedBox(width: 12)];
    if (p.isArcade) {
      trailing.add(Semantics(
        label: 'Score $score, combo times $combo',
        child: ExcludeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$score', style: p.display(18, color: p.right)),
              Text('COMBO ×$combo', style: p.body(11, color: p.secondary, weight: FontWeight.w800)),
            ],
          ),
        ),
      ));
    } else if (streak > 1) {
      trailing.add(Semantics(
        label: '$streak right in a row',
        child: ExcludeSemantics(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department_outlined, size: 18, color: p.highlight),
              const SizedBox(width: 2),
              Text('$streak in a row', style: p.body(13, color: p.highlight, weight: FontWeight.w700)),
            ],
          ),
        ),
      ));
    }

    return ScreenTopBar(
      onClose: onQuit,
      closeLabel: 'Quit to home',
      middle: middle,
      trailing: trailing,
    );
  }
}

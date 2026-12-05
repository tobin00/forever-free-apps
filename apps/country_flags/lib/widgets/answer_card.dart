import 'package:material_ui/material_ui.dart';

import '../models/country.dart';
import '../theme/flags_theme.dart';
import 'flag_widget.dart';

enum AnswerCardStatus {
  idle,
  selectedCorrect,
  selectedWrong,
  revealedCorrect,

  /// Answered, and this option was neither picked nor right.
  dimmed,
}

/// One answer option in a multiple-choice quiz question: a name row with a
/// letter key, or a flag tile.
///
/// [revealName] — for a flag tile, shows the country's name under the flag
///   once answered, so the player learns all four.
class AnswerCard extends StatelessWidget {
  final Country country;
  final String letter;
  final bool showFlag;
  final bool revealName;
  final AnswerCardStatus status;
  final VoidCallback? onTap;

  const AnswerCard({
    super.key,
    required this.country,
    required this.showFlag,
    this.letter = '',
    this.revealName = false,
    this.status = AnswerCardStatus.idle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isRight = status == AnswerCardStatus.selectedCorrect ||
        status == AnswerCardStatus.revealedCorrect;
    final isWrong = status == AnswerCardStatus.selectedWrong;
    final border = isRight ? p.right : (isWrong ? p.wrong : p.line);
    final bg = isRight
        ? Color.lerp(p.surface, p.right, 0.16)!
        : isWrong
            ? Color.lerp(p.surface, p.wrong, 0.12)!
            : p.surface;
    final radius = BorderRadius.circular(p.radius);

    final mark = isRight
        ? Icon(Icons.check_rounded, color: p.right, size: 24, semanticLabel: 'Right answer')
        : isWrong
            ? Icon(Icons.close_rounded, color: p.wrong, size: 24, semanticLabel: 'Your answer, wrong')
            : null;

    final key = Container(
      width: 30,
      height: 30,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.muted, width: 1.5),
      ),
      child: Text(letter, style: p.body(13, color: p.muted, weight: FontWeight.w700)),
    );

    final Widget content;
    if (showFlag) {
      content = Padding(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
        child: Column(
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Text(letter, style: p.body(12, color: p.muted, weight: FontWeight.w700)),
                ),
                const Spacer(),
                if (mark != null) mark,
              ],
            ),
            const SizedBox(height: 4),
            LayoutBuilder(builder: (context, c) {
              final w = (c.maxWidth - 8).clamp(60.0, 200.0);
              return Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: p.line),
                ),
                child: FlagWidget(isoCode: country.isoCode, height: w / 1.5, width: w, borderRadius: 6),
              );
            }),
            if (revealName) ...[
              const SizedBox(height: 6),
              Text(
                country.name,
                textAlign: TextAlign.center,
                style: p.body(13, weight: FontWeight.w600, height: 1.25),
              ),
            ],
          ],
        ),
      );
    } else {
      content = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              ExcludeSemantics(child: key),
              const SizedBox(width: 12),
              Expanded(
                child: Text(country.name, style: p.body(16, weight: FontWeight.w600, height: 1.3)),
              ),
              if (mark != null) ...[const SizedBox(width: 8), mark],
            ],
          ),
        ),
      );
    }

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: showFlag && !revealName ? 'Option $letter: flag of a country' : null,
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 200),
        opacity: status == AnswerCardStatus.dimmed ? 0.6 : 1,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            border: Border.all(color: border, width: 2),
            boxShadow: p.isArcade && isRight
                ? [BoxShadow(color: p.right.withValues(alpha: 0.45), blurRadius: 20)]
                : null,
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: radius,
            child: InkWell(onTap: onTap, borderRadius: radius, child: content),
          ),
        ),
      ),
    );
  }
}

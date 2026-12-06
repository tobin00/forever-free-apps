import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../theme/timer_theme.dart';

/// The icon for each phase. Work and Rest always differ in icon and wording as
/// well as colour.
IconData phaseIcon(Phase p) => p == Phase.work ? Icons.bolt_rounded : Icons.eco_rounded;

/// A paper card with a hairline border.
class FieldCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  const FieldCard({super.key, required this.child, this.padding = const EdgeInsets.all(14), this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(FieldPalette.radius),
      side: BorderSide(color: p.line),
    );
    return Material(
      color: p.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// A filled pill with the phase icon and its name.
class PhaseTag extends StatelessWidget {
  final Phase phase;
  final String? text;
  const PhaseTag(this.phase, {super.key, this.text});

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 4, 12, 4),
      decoration: BoxDecoration(color: p.phase(phase), borderRadius: BorderRadius.circular(99)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(phaseIcon(phase), size: 18, color: p.onPhase(phase)),
        const SizedBox(width: 4),
        Text(text ?? phase.label, style: p.display(14, color: p.onPhase(phase))),
      ]),
    );
  }
}

/// A square − or + button, 52dp, that repeats while held.
class StepButton extends StatefulWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onStep;
  const StepButton({super.key, required this.icon, required this.tooltip, required this.onStep});

  @override
  State<StepButton> createState() => _StepButtonState();
}

class _StepButtonState extends State<StepButton> {
  Timer? _repeat;

  void _stop() {
    _repeat?.cancel();
    _repeat = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final enabled = widget.onStep != null;
    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: widget.tooltip,
        excludeSemantics: true,
        child: GestureDetector(
          onLongPressStart: enabled
              ? (_) {
                  _repeat = Timer.periodic(const Duration(milliseconds: 110), (_) {
                    if (widget.onStep == null) return _stop();
                    widget.onStep!();
                  });
                }
              : null,
          onLongPressEnd: (_) => _stop(),
          onLongPressCancel: _stop,
          child: Material(
            color: p.bg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(FieldPalette.radius),
              side: BorderSide(color: p.line, width: 2),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(FieldPalette.radius),
              onTap: enabled
                  ? () {
                      HapticFeedback.selectionClick();
                      widget.onStep!();
                    }
                  : null,
              child: SizedBox(
                width: 52,
                height: 52,
                child: Icon(widget.icon, size: 26, color: enabled ? p.ink : p.muted.withValues(alpha: 0.5)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rubber-stamp label ("DONE", "PAUSED").
class Stamp extends StatelessWidget {
  final String text;
  final double size;
  final Color? color;
  const Stamp(this.text, {super.key, this.size = 20, this.color});

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    final c = color ?? p.work;
    return Transform.rotate(
      angle: -0.12,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: size * 0.5, vertical: size * 0.2),
        decoration: BoxDecoration(
          border: Border.all(color: c, width: 3),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text, style: p.display(size, color: c).copyWith(letterSpacing: size * 0.1)),
      ),
    );
  }
}

/// The airmail edge across the top of a paper card.
class AirmailEdge extends StatelessWidget {
  const AirmailEdge({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    return SizedBox(
      height: 7,
      child: CustomPaint(painter: _AirmailPainter(p.work, p.rest), size: const Size(double.infinity, 7)),
    );
  }
}

class _AirmailPainter extends CustomPainter {
  final Color a;
  final Color b;
  _AirmailPainter(this.a, this.b);

  @override
  void paint(Canvas canvas, Size size) {
    var x = 0.0;
    var i = 0;
    while (x < size.width) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 14, size.height), Paint()..color = i.isEven ? a : b);
      x += 22;
      i++;
    }
  }

  @override
  bool shouldRepaint(_AirmailPainter old) => old.a != a || old.b != b;
}

/// Asks for a duration in minutes and seconds.
Future<int?> askDuration(BuildContext context, {required String title, required int initial}) =>
    showDialog<int>(context: context, builder: (_) => _DurationDialog(title: title, initial: initial));

/// Asks for a whole number.
Future<int?> askNumber(BuildContext context, {required String title, required int initial}) =>
    showDialog<int>(context: context, builder: (_) => _NumberDialog(title: title, initial: initial));

class _DurationDialog extends StatefulWidget {
  final String title;
  final int initial;
  const _DurationDialog({required this.title, required this.initial});

  @override
  State<_DurationDialog> createState() => _DurationDialogState();
}

class _DurationDialogState extends State<_DurationDialog> {
  late final _min = TextEditingController(text: '${widget.initial ~/ 60}');
  late final _sec = TextEditingController(text: '${widget.initial % 60}');

  @override
  void dispose() {
    _min.dispose();
    _sec.dispose();
    super.dispose();
  }

  void _done() {
    final m = int.tryParse(_min.text) ?? 0;
    final s = int.tryParse(_sec.text) ?? 0;
    Navigator.of(context).pop(m * 60 + s);
  }

  @override
  Widget build(BuildContext context) {
    final digits = [FilteringTextInputFormatter.digitsOnly];
    return AlertDialog(
      title: Text(widget.title),
      content: Row(children: [
        Expanded(
          child: TextField(
            controller: _min,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: const InputDecoration(labelText: 'Minutes'),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _sec,
            keyboardType: TextInputType.number,
            inputFormatters: digits,
            decoration: const InputDecoration(labelText: 'Seconds'),
            onSubmitted: (_) => _done(),
          ),
        ),
      ]),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _done, child: const Text('Set')),
      ],
    );
  }
}

class _NumberDialog extends StatefulWidget {
  final String title;
  final int initial;
  const _NumberDialog({required this.title, required this.initial});

  @override
  State<_NumberDialog> createState() => _NumberDialogState();
}

class _NumberDialogState extends State<_NumberDialog> {
  late final _c = TextEditingController(text: '${widget.initial}');

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(int.tryParse(_c.text));

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _c,
        autofocus: true,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(onPressed: _done, child: const Text('Set')),
      ],
    );
  }
}

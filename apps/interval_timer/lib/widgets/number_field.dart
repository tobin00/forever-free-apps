import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// A labelled whole-number field with − and + buttons (48dp targets).
class NumberField extends StatefulWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final int step;
  final String? suffix;
  final Color? accent;
  final ValueChanged<int> onChanged;

  const NumberField({
    super.key,
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.step = 1,
    this.suffix,
    this.accent,
  });

  @override
  State<NumberField> createState() => _NumberFieldState();
}

class _NumberFieldState extends State<NumberField> {
  late final TextEditingController _c = TextEditingController(text: '${widget.value}');
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _commit(_c.text, normalise: true);
    });
  }

  @override
  void didUpdateWidget(NumberField old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus && _c.text != '${widget.value}') {
      _c.text = '${widget.value}';
    }
  }

  @override
  void dispose() {
    _c.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _commit(String text, {bool normalise = false}) {
    final v = int.tryParse(text);
    if (v == null) {
      if (normalise) _c.text = '${widget.value}';
      return;
    }
    final clamped = v.clamp(widget.min, widget.max);
    if (normalise) _c.text = '$clamped';
    if (clamped != widget.value) widget.onChanged(clamped);
  }

  void _bump(int delta) {
    final v = (widget.value + delta).clamp(widget.min, widget.max);
    _c.text = '$v';
    if (v != widget.value) widget.onChanged(v);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = widget.accent ?? theme.colorScheme.primary;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border(left: BorderSide(color: accent, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.label, style: theme.textTheme.labelLarge?.copyWith(color: accent, fontWeight: FontWeight.w700)),
          Row(
            children: [
              IconButton(
                tooltip: 'Decrease ${widget.label.toLowerCase()}',
                onPressed: widget.value > widget.min ? () => _bump(-widget.step) : null,
                icon: const Icon(Icons.remove),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
              Expanded(
                child: TextField(
                  controller: _c,
                  focusNode: _focus,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  decoration: InputDecoration(
                    isDense: true,
                    border: InputBorder.none,
                    suffixText: widget.suffix,
                  ),
                  onChanged: _commit,
                  onSubmitted: (t) => _commit(t, normalise: true),
                  // Accessibility: the label is read with the value.
                  onTapOutside: (_) => _focus.unfocus(),
                ),
              ),
              IconButton(
                tooltip: 'Increase ${widget.label.toLowerCase()}',
                onPressed: widget.value < widget.max ? () => _bump(widget.step) : null,
                icon: const Icon(Icons.add),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

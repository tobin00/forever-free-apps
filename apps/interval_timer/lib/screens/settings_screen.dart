import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_app_core/shared_app_core.dart';

import '../audio/beeper.dart';
import '../providers/app_providers.dart';
import '../theme/timer_theme.dart';
import '../widgets/field_widgets.dart';
import 'about_screen.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _preview = Beeper();
  final _timers = <Timer>[];

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    _preview.dispose();
    super.dispose();
  }

  Future<void> _play(TimerSettings s, {bool countdown = false}) async {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
    try {
      await _preview.prepare(s.sound, s.effectiveVolume);
      if (!countdown) {
        await _preview.beep(isFinal: false);
        return;
      }
      for (var i = 0; i < 3; i++) {
        _timers.add(Timer(Duration(seconds: i), () => _preview.beep(isFinal: i == 2).catchError((_) {})));
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(settingsProvider);
    final n = ref.read(settingsProvider.notifier);
    final p = context.field;
    Widget heading(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(2, 20, 0, 8),
          child: Semantics(header: true, child: Text(t.toUpperCase(), style: p.label())),
        );
    Widget switchCard(String title, String sub, bool value, ValueChanged<bool> onChanged) => FieldCard(
          padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
          child: MergeSemantics(
            child: Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: p.display(16)),
                  Text(sub, style: p.body(13, color: p.muted)),
                ]),
              ),
              Switch(value: value, onChanged: onChanged),
            ]),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ContentWidth(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            heading('Countdown sound'),
            SegmentedButton<BeepSound>(
              showSelectedIcon: false,
              segments: [
                for (final b in BeepSound.values) ButtonSegment(value: b, label: Text(b.label)),
              ],
              selected: {s.sound},
              onSelectionChanged: (v) {
                final next = s.copyWith(sound: v.first);
                n.update(next);
                _play(next);
              },
            ),
            const SizedBox(height: 10),
            FieldCard(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  Expanded(child: Text('Volume', style: p.display(16))),
                  Text('${(s.volume * 100).round()}%', style: p.display(16)),
                ]),
                Slider(
                  value: s.volume,
                  divisions: 20,
                  semanticFormatterCallback: (v) => '${(v * 100).round()} percent',
                  onChanged: (v) => n.update(s.copyWith(volume: v)),
                  onChangeEnd: (v) => _play(s.copyWith(volume: v)),
                ),
                SizedBox(
                  height: 48,
                  child: OutlinedButton.icon(
                    onPressed: s.muted ? null : () => _play(s, countdown: true),
                    icon: const Icon(Icons.volume_up_outlined),
                    label: const Text('Play 3 · 2 · 1'),
                    style: OutlinedButton.styleFrom(minimumSize: const Size(48, 48), textStyle: p.display(16)),
                  ),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            switchCard('Mute beeps', 'The dial still ticks for the last 3 seconds', s.muted,
                (v) => n.update(s.copyWith(muted: v))),
            const SizedBox(height: 8),
            Text(
              'Three beeps end every phase; the last one is longer.',
              style: p.body(13, color: p.muted),
            ),
            heading('Dial look'),
            Row(children: [
              for (final d in DialStyle.values) ...[
                if (d != DialStyle.values.first) const SizedBox(width: 8),
                Expanded(child: _LookCard(style: d, selected: s.style == d, onTap: () => n.update(s.copyWith(style: d)))),
              ],
            ]),
            const SizedBox(height: 8),
            Text(s.style.description, style: p.body(13, color: p.muted)),
            heading('Screen'),
            switchCard('Keep the screen on', 'Only while a workout is running', s.keepAwake,
                (v) => n.update(s.copyWith(keepAwake: v))),
            heading('Appearance'),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: ThemeMode.system, label: Text('Auto')),
                ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
              ],
              selected: {s.themeMode},
              onSelectionChanged: (v) => n.update(s.copyWith(themeMode: v.first)),
            ),
            const SizedBox(height: 8),
            Text("Auto follows your phone's light or dark setting.", style: p.body(13, color: p.muted)),
            const SizedBox(height: 20),
            FieldCard(
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AboutScreen())),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
              child: Row(children: [
                Icon(Icons.info_outline, color: p.ink),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('About', style: p.display(17)),
                    Text('Free forever, no ads, no account. Works offline.', style: p.body(13, color: p.muted)),
                  ]),
                ),
                Icon(Icons.chevron_right_rounded, color: p.muted),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _LookCard extends StatelessWidget {
  final DialStyle style;
  final bool selected;
  final VoidCallback onTap;
  const _LookCard({required this.style, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = context.field;
    return Semantics(
      button: true,
      selected: selected,
      label: 'Dial look: ${style.label}',
      excludeSemantics: true,
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FieldPalette.radius),
          side: BorderSide(color: selected ? p.primary : p.line, width: selected ? 3 : 2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(FieldPalette.radius),
          onTap: onTap,
          child: SizedBox(
            height: 116,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              SizedBox(width: 56, height: 56, child: CustomPaint(painter: _MiniDial(style, p))),
              const SizedBox(height: 8),
              Text(style.label, style: p.display(14), textAlign: TextAlign.center),
            ]),
          ),
        ),
      ),
    );
  }
}

class _MiniDial extends CustomPainter {
  final DialStyle style;
  final FieldPalette p;
  _MiniDial(this.style, this.p);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    Paint stroke(Color color, double w) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..color = color;
    switch (style) {
      case DialStyle.ring:
        canvas.drawCircle(c, 25, stroke(p.track, 3));
        canvas.drawArc(Rect.fromCircle(center: c, radius: 25), -1.57, 4.2, false, stroke(p.overall, 3));
        canvas.drawCircle(c, 17, stroke(p.track, 6));
        canvas.drawArc(Rect.fromCircle(center: c, radius: 17), -1.57, 4.6, false, stroke(p.work, 6));
      case DialStyle.big:
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromCenter(center: c, width: 54, height: 44), const Radius.circular(8)),
          Paint()..color = p.work,
        );
        final tp = TextPainter(
          text: TextSpan(text: '24', style: p.display(24, color: p.onWork)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
      case DialStyle.calm:
        canvas.drawCircle(c, 22, stroke(p.rest, 3));
    }
  }

  @override
  bool shouldRepaint(_MiniDial old) => old.style != style || old.p != p;
}

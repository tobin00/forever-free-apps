import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/nato_entry.dart';
import '../providers/audio_provider.dart';
import '../providers/progress_provider.dart';
import '../theme/notes_theme.dart';
import 'ui.dart';

/// A single row in the Reference screen showing letter, NATO word,
/// official pronunciation, whether it is known, and a play button for the
/// audio clip.
class NatoEntryCard extends ConsumerWidget {
  final NatoEntry entry;

  const NatoEntryCard({super.key, required this.entry});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final isPlaying = ref.watch(audioProvider) == entry.word;
    final known =
        ref.watch(progressProvider.select((s) => s.isKnown(entry.letter)));

    return Panel(
      padding: const EdgeInsets.fromLTRB(10, 6, 4, 6),
      child: Row(
        children: [
          Semantics(
            label:
                '${entry.letter}: ${entry.word}, pronounced ${entry.pronunciation}${known ? ', known' : ''}',
            excludeSemantics: true,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                LetterBadge(entry.letter),
                const SizedBox(width: 14),
              ],
            ),
          ),
          Expanded(
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child:
                            Text(entry.word, maxLines: 1, style: p.display(20)),
                      ),
                      if (known)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle, size: 15, color: p.right),
                            const SizedBox(width: 3),
                            Text('Known',
                                style: p.body(12,
                                    weight: FontWeight.w700, color: p.right)),
                          ],
                        ),
                    ],
                  ),
                  Text(entry.pronunciation, style: p.tape(14, color: p.muted)),
                ],
              ),
            ),
          ),
          IconButton(
            icon: Icon(isPlaying
                ? Icons.stop_circle_outlined
                : Icons.play_circle_outline),
            iconSize: 30,
            color: p.primary,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            tooltip: isPlaying ? 'Stop ${entry.word}' : 'Play ${entry.word}',
            onPressed: () =>
                ref.read(audioProvider.notifier).toggle(entry.word),
          ),
        ],
      ),
    );
  }
}

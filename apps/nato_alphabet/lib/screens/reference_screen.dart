import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app.dart';
import '../data/nato_alphabet.dart';
import '../providers/audio_provider.dart';
import '../theme/notes_theme.dart';
import '../widgets/nato_entry_card.dart';
import '../widgets/ui.dart';

class ReferenceScreen extends ConsumerWidget {
  const ReferenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    return PopScope(
      // Leaving the list stops any clip that is still playing.
      onPopInvokedWithResult: (_, __) =>
          ref.read(audioProvider.notifier).stop(),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              ScreenTopBar(
                onClose: () => leaveScreen(context),
                closeIcon: Icons.arrow_back,
                middle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                        header: true,
                        child: Text('A to Z', style: p.display(24))),
                    Text('Tap play to hear each word',
                        style: p.body(13, color: p.muted)),
                  ],
                ),
              ),
              Expanded(
                child: LayoutBuilder(builder: (context, c) {
                  final columns =
                      c.maxWidth >= 900 ? 3 : (c.maxWidth >= 620 ? 2 : 1);
                  const entries = NatoData.entries;
                  final rows = (entries.length / columns).ceil();
                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                    itemCount: rows + 1,
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return const Padding(
                          padding: EdgeInsets.only(bottom: 10),
                          child: PageWidth(maxWidth: 1180, child: _WikiBlurb()),
                        );
                      }
                      final start = (i - 1) * columns;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: PageWidth(
                          maxWidth: 1180,
                          child: IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (var k = 0; k < columns; k++) ...[
                                  if (k > 0) const SizedBox(width: 8),
                                  Expanded(
                                    child: start + k < entries.length
                                        ? NatoEntryCard(
                                            entry: entries[start + k])
                                        : const SizedBox.shrink(),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Header blurb with a tappable Wikipedia link.
class _WikiBlurb extends StatelessWidget {
  const _WikiBlurb();

  static final _wikiUri =
      Uri.parse('https://en.wikipedia.org/wiki/NATO_phonetic_alphabet');

  Future<void> _launchWiki() async {
    try {
      await launchUrl(_wikiUri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // If no browser is available, silently ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'The NATO phonetic alphabet gives every letter a code word, so letters '
            'are not misheard over the radio or the phone. The capitals show which '
            'part of each word to stress.',
            style: p.body(14),
          ),
          // A full-size tap target for the link, not just the words.
          Semantics(
            link: true,
            label: 'Read more on Wikipedia, opens your browser',
            excludeSemantics: true,
            child: InkWell(
              onTap: _launchWiki,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text.rich(
                        TextSpan(
                          text: 'Read more on Wikipedia',
                          style: p
                              .body(14,
                                  weight: FontWeight.w700, color: p.primary)
                              .copyWith(
                                decoration: TextDecoration.underline,
                                decorationColor: p.primary,
                              ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.open_in_new, size: 16, color: p.primary),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

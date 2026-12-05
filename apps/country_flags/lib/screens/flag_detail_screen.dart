import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/countries.dart';
import '../data/flag_history.dart';
import '../providers/progress_provider.dart';
import '../theme/flags_theme.dart';
import '../widgets/flag_facts.dart';
import '../widgets/ui.dart';

/// One flag, big, with its story.
class FlagDetailScreen extends ConsumerWidget {
  final String isoCode;
  const FlagDetailScreen({super.key, required this.isoCode});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final country = CountriesData.all.where((c) => c.isoCode == isoCode).firstOrNull;
    final history = ref.watch(flagHistoryProvider).value?[isoCode];
    final flag = ref.watch(progressProvider).flags[isoCode];

    if (country == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Flag not found')));
    }

    final status = flag == null
        ? 'Not quizzed yet'
        : flag.isMastered
            ? 'Stamped in your passport'
            : '${flag.streak} of $masteryStreak right in a row towards its stamp';

    return Scaffold(
      appBar: AppBar(
        title: Text(p.isArcade ? country.name.toUpperCase() : country.name),
        leading: const BackButton(),
      ),
      body: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 760;
        final flagView = Column(
          children: [
            LayoutBuilder(
              builder: (context, c2) => FramedFlag(
                isoCode: isoCode,
                width: c2.maxWidth.clamp(160.0, 420.0) - 8,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(flag?.isMastered ?? false ? Icons.verified : Icons.flag_outlined,
                    size: 18, color: p.regionColor(country.region)),
                const SizedBox(width: 6),
                Flexible(child: Text(status, style: p.body(13, color: p.muted))),
              ],
            ),
          ],
        );
        final facts = FlagFacts(country: country, history: history);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: PageWidth(
            maxWidth: wide ? 1080 : 640,
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: flagView),
                      const SizedBox(width: 32),
                      Expanded(flex: 6, child: facts),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [flagView, const SizedBox(height: 20), facts],
                  ),
          ),
        );
      }),
    );
  }
}

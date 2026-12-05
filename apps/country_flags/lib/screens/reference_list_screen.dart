import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/countries.dart';
import '../models/country.dart';
import '../providers/progress_provider.dart';
import '../theme/flags_theme.dart';
import '../widgets/ui.dart';

/// Every flag A to Z, searchable; tap one for its story.
class ReferenceListScreen extends ConsumerStatefulWidget {
  const ReferenceListScreen({super.key});

  @override
  ConsumerState<ReferenceListScreen> createState() => _ReferenceListScreenState();
}

class _ReferenceListScreenState extends ConsumerState<ReferenceListScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Country> get _filtered {
    final q = _query.toLowerCase().trim();
    final list = q.isEmpty
        ? CountriesData.all
        : CountriesData.all.where((c) => c.name.toLowerCase().contains(q)).toList();
    return [...list]..sort((a, b) => a.name.compareTo(b.name));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final progress = ref.watch(progressProvider);
    final filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: Text(p.isArcade ? 'ALL FLAGS' : 'All flags'),
        leading: const BackButton(),
      ),
      body: Column(
        children: [
          PageWidth(
            maxWidth: 1000,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search countries',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.clear),
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(child: Text('No countries match "$_query"', style: p.body(15, color: p.muted)))
                : LayoutBuilder(builder: (context, c) {
                    final columns = (c.maxWidth / 330).floor().clamp(1, 3);
                    return PageWidth(
                      maxWidth: 1000,
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 10,
                          mainAxisExtent: 72 * MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6),
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, i) => _FlagRow(
                          country: filtered[i],
                          mastered: progress.isMastered(filtered[i].isoCode),
                        ),
                      ),
                    );
                  }),
          ),
        ],
      ),
    );
  }
}

class _FlagRow extends StatelessWidget {
  final Country country;
  final bool mastered;
  const _FlagRow({required this.country, required this.mastered});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(p.radius);
    return Semantics(
      button: true,
      label: '${country.name}${mastered ? ', stamped in your passport' : ''}',
      child: ExcludeSemantics(
        child: Material(
          color: p.surface,
          shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: p.line, width: 1.5)),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => context.push('/flag/${country.isoCode}'),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  FramedFlag(isoCode: country.isoCode, width: 54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(country.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: p.body(15, weight: FontWeight.w600, height: 1.25)),
                        Text(country.region, style: p.body(12, color: p.muted)),
                      ],
                    ),
                  ),
                  if (mastered) Icon(Icons.verified_outlined, color: p.regionColor(country.region)),
                  Icon(Icons.chevron_right, color: p.muted),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

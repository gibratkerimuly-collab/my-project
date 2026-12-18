import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/demo_data.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';
import '../cruises/cruises_screen.dart';
import '../destinations/destination_detail_screen.dart';
import '../flights/flight_screens.dart';
import '../hotels/hotel_screens.dart';
import '../planner/planner_screens.dart';
import '../tours/tour_screens.dart';
import 'filters_sheet.dart';

/// Applies search text, category chip and the Filters sheet to destinations.
List<Destination> filterDestinations(BuildContext context, AppState s, String query) {
  final q = query.trim().toLowerCase();
  final f = s.filters;
  return kDestinations.where((d) {
    if (q.isNotEmpty) {
      final hay = [d.name.en, d.name.ru, d.name.kk, d.country.en, d.country.ru, d.country.kk].map((e) => e.toLowerCase());
      if (!hay.any((e) => e.contains(q))) return false;
    }
    if (s.exploreCategory != null && !d.categories.contains(s.exploreCategory)) return false;
    if (d.rating < f.minRating) return false;
    if (d.priceFrom < f.minBudget) return false;
    if (f.maxBudget < 5000 && d.priceFrom > f.maxBudget) return false;
    final tours = kTours.where((t) => t.destinationId == d.id).toList();
    if (f.type == 'group' && tours.isEmpty) return false;
    if (f.start != null || f.end != null) {
      if (tours.isNotEmpty) {
        final ok = tours.any((t) =>
            (f.start == null || !t.end.isBefore(f.start!)) && (f.end == null || !t.start.isAfter(f.end!)));
        if (!ok) return false;
      }
    }
    return true;
  }).toList();
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _search = TextEditingController();
  String _selected = 'tokyo';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final top = MediaQuery.paddingOf(context).top;
    final results = filterDestinations(context, s, _search.text);
    final sel = destinationById(_selected);

    final shortcuts = <(IconData, String, Widget Function())>[
      (Icons.flight_outlined, 'plan.flights', () => const FlightSearchScreen()),
      (Icons.bed_outlined, 'plan.hotels', () => const HotelSearchScreen()),
      (Icons.directions_boat_outlined, 'plan.cruises', () => const CruisesScreen()),
      (Icons.person_pin_circle_outlined, 'plan.solo', () => const SoloPlannerScreen()),
      (Icons.auto_awesome_outlined, 'plan.ai', () => const AiPlannerScreen()),
      (Icons.pie_chart_outline, 'plan.budget', () => const SmartBudgetScreen()),
      (Icons.checklist_rtl, 'plan.checklist', () => const ChecklistScreen()),
    ];

    return ListView(
      padding: EdgeInsets.only(top: top + 12, bottom: 24),
      children: [
        Padding(
          padding: kScreenPad,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Overline(context.t('home.edit')),
                const SizedBox(height: 4),
                Text(upper(context.t('nav.explore')), style: WText.display.copyWith(fontSize: 44, height: 1.05)),
              ]),
            ),
            Material(
              color: WColors.sand,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => push(context, const GroupToursScreen()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Text(context.t('explore.groupTours'), style: WText.label.copyWith(fontSize: 15)),
                    const SizedBox(width: 6),
                    const Icon(Icons.north_east, size: 16),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        Padding(
          padding: kScreenPad,
          child: Row(children: [
            Expanded(
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                style: WText.body.copyWith(fontSize: 17),
                decoration: wInputDecoration(context.t('explore.searchHint'), prefix: const Icon(Icons.search, color: WColors.deepBlue))
                    .copyWith(contentPadding: const EdgeInsets.symmetric(vertical: 20)),
              ),
            ),
            const SizedBox(width: 10),
            Material(
              color: WColors.white,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => showFiltersSheet(context),
                child: SizedBox(
                  width: 62,
                  height: 62,
                  child: Stack(alignment: Alignment.center, children: [
                    const Icon(Icons.tune, color: WColors.deepBlue),
                    if (!s.filters.isDefault)
                      Positioned(top: 14, right: 14, child: Container(width: 9, height: 9, decoration: const BoxDecoration(color: WColors.coral, shape: BoxShape.circle))),
                  ]),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        ChipRow(
          labels: [for (final c in kCategories) context.t('cat.$c')],
          selected: s.exploreCategory == null ? null : kCategories.indexOf(s.exploreCategory!),
          onSelect: (i) => s.setExploreCategory(s.exploreCategory == kCategories[i] ? null : kCategories[i]),
        ),
        const SizedBox(height: 22),
        Padding(
          padding: kScreenPad,
          child: Row(children: [
            Expanded(child: Text(context.t('explore.worldExplorer'), style: WText.h2)),
            Text(upper(context.t('explore.tapPin')), style: WText.caption.copyWith(fontSize: 13)),
          ]),
        ),
        const SizedBox(height: 12),
        // Interactive map preview
        Padding(
          padding: kScreenPad,
          child: Container(
            decoration: BoxDecoration(color: WColors.mapSea, borderRadius: BorderRadius.circular(28)),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              LayoutBuilder(builder: (context, c) {
                final w = c.maxWidth;
                final h = w * 566 / 1407;
                return SizedBox(
                  width: w,
                  height: h,
                  child: Stack(children: [
                    Image.asset(img.worldMap, width: w, height: h, fit: BoxFit.fill),
                    for (final d in kDestinations.where((d) => d.mapX != null))
                      Positioned(
                        left: d.mapX! * w - 24,
                        top: d.mapY! * h - 30,
                        width: 48,
                        height: 48,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => setState(() => _selected = d.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: _selected == d.id ? WColors.deepBlue : Colors.transparent, width: 2),
                            ),
                          ),
                        ),
                      ),
                  ]),
                );
              }),
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
                child: WCard(
                  padding: const EdgeInsets.all(10),
                  radius: 18,
                  onTap: () => push(context, DestinationDetailScreen(destination: sel)),
                  child: Row(children: [
                    Photo(sel.image, width: 54, height: 54, radius: 12),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(sel.name.of(context), style: WText.h2),
                        Text('${sel.country.of(context)} · ${sel.type.of(context)}', style: WText.label),
                      ]),
                    ),
                    const Icon(Icons.chevron_right),
                  ]),
                ),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 22),
        Padding(padding: kScreenPad, child: Text(context.t('explore.plan'), style: WText.h2)),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: kScreenPad,
            itemCount: shortcuts.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (_, i) {
              final sc = shortcuts[i];
              return Material(
                color: WColors.white,
                shape: const StadiumBorder(side: BorderSide(color: WColors.border)),
                child: InkWell(
                  customBorder: const StadiumBorder(),
                  onTap: () => push(context, sc.$3()),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(children: [
                      Icon(sc.$1, size: 20, color: WColors.coral),
                      const SizedBox(width: 8),
                      Text(context.t(sc.$2), style: WText.label.copyWith(fontSize: 15)),
                    ]),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 26),
        Padding(padding: kScreenPad, child: Text(context.t('explore.discover'), style: WText.h1.copyWith(fontSize: 26))),
        const SizedBox(height: 14),
        if (results.isEmpty)
          EmptyState(icon: Icons.travel_explore, title: context.t('search.none'), body: context.t('search.noneBody'))
        else
          Padding(
            padding: kScreenPad,
            child: LayoutBuilder(builder: (context, c) {
              final w = (c.maxWidth - 14) / 2;
              return Wrap(spacing: 14, runSpacing: 14, children: [
                for (final d in results)
                  PhotoTile(
                    width: w,
                    height: 220,
                    image: d.image,
                    overline: d.name.of(context),
                    title: d.country.of(context),
                    onTap: () => push(context, DestinationDetailScreen(destination: d)),
                  ),
              ]);
            }),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/demo_data.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';
import '../cruises/cruises_screen.dart';
import '../destinations/destination_detail_screen.dart';
import '../hotels/hotel_screens.dart';
import '../tours/tour_screens.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});
  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  int _tab = 0; // destinations, hotels, tours, wishlist

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final top = MediaQuery.paddingOf(context).top;

    // (favId, image, title, subtitle, onTap)
    final items = <(String, String, String, String, VoidCallback)>[];
    switch (_tab) {
      case 0:
        for (final d in kDestinations.where((d) => s.isFav('dest:${d.id}'))) {
          items.add(('dest:${d.id}', d.image, d.name.of(context), d.country.of(context), () => push(context, DestinationDetailScreen(destination: d))));
        }
      case 1:
        for (final h in kHotels.where((h) => s.isFav('hotel:${h.id}'))) {
          items.add(('hotel:${h.id}', h.image, h.name.of(context), h.location.of(context), () => push(context, HotelDetailScreen(hotel: h))));
        }
      case 2:
        for (final t in kTours.where((t) => s.isFav('tour:${t.id}'))) {
          items.add(('tour:${t.id}', t.image, t.title.of(context), fmtRange(context, t.start, t.end), () => push(context, TourDetailScreen(tour: t))));
        }
      default:
        for (final c in kCruises.where((c) => s.isFav('cruise:${c.id}'))) {
          items.add(('cruise:${c.id}', c.image, c.name.of(context), c.ports.of(context), () => push(context, CruiseDetailScreen(cruise: c))));
        }
    }
    final labels = ['fav.destinations', 'fav.hotels', 'fav.tours', 'fav.wishlist'];

    return Column(children: [
      Container(
        color: WColors.white,
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(20, top + 16, 20, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.t('nav.favorites'), style: WText.h1.copyWith(fontSize: 34)),
          Text(context.t('fav.sub'), style: WText.body.copyWith(color: WColors.muted)),
        ]),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 18, 20, 24), children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: labels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (_, i) => WChip(context.t(labels[i]), selected: _tab == i, height: 52, onTap: () => setState(() => _tab = i)),
            ),
          ),
          const SizedBox(height: 14),
          Text(context.tp('fav.count', {'n': items.length, 'k': context.t(labels[_tab]).toLowerCase()}), style: WText.body.copyWith(color: WColors.muted)),
          const SizedBox(height: 12),
          if (_tab == 3 && s.savedPlans.isNotEmpty) ...[
            for (final p in s.savedPlans)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: WCard(
                  radius: 18,
                  child: Row(children: [
                    const Icon(Icons.bookmark_outline, color: WColors.coral),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(context.tp('ai.planTitle', {'n': p.days, 'd': destinationById(p.destinationId).name.of(context)}), style: WText.h3),
                        Text('${fmtRange(context, p.start, p.end)} · ${s.money(p.estimate)}', style: WText.label.copyWith(fontWeight: FontWeight.w400)),
                      ]),
                    ),
                  ]),
                ),
              ),
          ],
          if (items.isEmpty && !(_tab == 3 && s.savedPlans.isNotEmpty))
            EmptyState(icon: Icons.favorite_border, title: context.t('fav.empty'), body: context.t('fav.emptyBody')),
          LayoutBuilder(builder: (context, c) {
            final w = (c.maxWidth - 14) / 2;
            return Wrap(spacing: 14, runSpacing: 14, children: [
              for (final it in items)
                SizedBox(
                  width: w,
                  child: WCard(
                    padding: const EdgeInsets.all(8),
                    radius: 24,
                    shadow: true,
                    onTap: it.$5,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Stack(children: [
                        Photo(it.$2, height: 150, width: double.infinity, radius: 18),
                        Positioned(right: 8, top: 8, child: HeartButton(it.$1, size: 40)),
                      ]),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(it.$3, maxLines: 2, overflow: TextOverflow.ellipsis, style: WText.h3.copyWith(fontSize: 19)),
                          Text(it.$4, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
                        ]),
                      ),
                    ]),
                  ),
                ),
            ]);
          }),
        ]),
      ),
    ]);
  }
}

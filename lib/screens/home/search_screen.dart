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

bool _match(String q, List<String> fields) {
  final l = q.trim().toLowerCase();
  if (l.isEmpty) return true;
  return fields.any((f) => f.toLowerCase().contains(l));
}

/// Search across destinations, tours, cruises and hotels (works in any language).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Widget _row(String image, String title, String sub, VoidCallback onTap) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: WCard(
          padding: const EdgeInsets.all(10),
          onTap: onTap,
          child: Row(children: [
            Photo(image, width: 64, height: 64, radius: 14),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.h3),
                Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(color: WColors.muted)),
              ]),
            ),
            const Icon(Icons.chevron_right),
          ]),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final q = _c.text;
    final s = context.watch<AppState>();
    final dests = kDestinations.where((d) => _match(q, [d.name.en, d.name.ru, d.name.kk, d.country.en, d.country.ru, d.country.kk])).toList();
    final tours = kTours.where((t) => _match(q, [t.title.en, t.title.ru, t.title.kk, t.route.en])).toList();
    final cruises = kCruises.where((t) => _match(q, [t.name.en, t.ports.en, t.ports.ru, t.ports.kk])).toList();
    final hotels = kHotels.where((h) => _match(q, [h.name.en, h.location.en, h.location.ru, h.location.kk])).toList();
    final empty = dests.isEmpty && tours.isEmpty && cruises.isEmpty && hotels.isEmpty;

    return Scaffold(
      appBar: WAppBar(context.t('search.title')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        TextField(
          controller: _c,
          autofocus: true,
          onChanged: (_) => setState(() {}),
          style: WText.body.copyWith(fontSize: 17),
          decoration: wInputDecoration(context.t('home.where'), prefix: const Icon(Icons.search, color: WColors.deepBlue)).copyWith(
            suffixIcon: q.isEmpty
                ? null
                : IconButton(icon: const Icon(Icons.close), onPressed: () => setState(_c.clear)),
          ),
        ),
        const SizedBox(height: 16),
        if (q.isEmpty) ...[
          Text(context.t('search.popular'), style: WText.h3),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final d in kDestinations)
              WChip(d.name.of(context), check: false, onTap: () => setState(() => _c.text = d.name.of(context))),
          ]),
          const SizedBox(height: 20),
        ],
        if (empty) EmptyState(icon: Icons.search_off, title: context.t('search.none'), body: context.t('search.noneBody')),
        if (dests.isNotEmpty) ...[
          Text(context.t('search.destinations'), style: WText.h3),
          const SizedBox(height: 10),
          for (final d in dests)
            _row(d.image, d.name.of(context), d.country.of(context),
                () => push(context, DestinationDetailScreen(destination: d))),
        ],
        if (tours.isNotEmpty) ...[
          Text(context.t('search.tours'), style: WText.h3),
          const SizedBox(height: 10),
          for (final t in tours)
            _row(t.image, t.title.of(context), '${fmtRange(context, t.start, t.end)} · ${s.money(t.price)}',
                () => push(context, TourDetailScreen(tour: t))),
        ],
        if (cruises.isNotEmpty) ...[
          Text(context.t('search.cruises'), style: WText.h3),
          const SizedBox(height: 10),
          for (final c in cruises)
            _row(c.image, c.name.of(context), c.ports.of(context), () => push(context, CruiseDetailScreen(cruise: c))),
        ],
        if (hotels.isNotEmpty) ...[
          Text(context.t('search.hotels'), style: WText.h3),
          const SizedBox(height: 10),
          for (final h in hotels)
            _row(h.image, h.name.of(context), '${h.location.of(context)} · ${s.money(h.price)}',
                () => push(context, HotelDetailScreen(hotel: h))),
        ],
      ]),
    );
  }
}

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
import '../flights/flight_screens.dart';
import '../hotels/hotel_screens.dart';
import '../planner/planner_screens.dart';
import '../tours/tour_screens.dart';

class DestinationDetailScreen extends StatefulWidget {
  final Destination destination;
  const DestinationDetailScreen({super.key, required this.destination});
  @override
  State<DestinationDetailScreen> createState() => _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  late String _main = widget.destination.image;

  @override
  Widget build(BuildContext context) {
    final d = widget.destination;
    final s = context.watch<AppState>();
    final tours = kTours.where((t) => t.destinationId == d.id).toList();
    final hotels = kHotels.where((h) => h.destinationId == d.id).toList();
    final gallery = [d.image, ...d.gallery.where((g) => g != d.image)];

    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: Stack(children: [
            SizedBox(
              height: 380,
              width: double.infinity,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 250),
                child: Image.asset(_main, key: ValueKey(_main), fit: BoxFit.cover, width: double.infinity, height: 380),
              ),
            ),
            Positioned(
              top: MediaQuery.paddingOf(context).top + 8,
              left: 20,
              right: 20,
              child: Row(children: [
                CircleIconButton(Icons.arrow_back, size: 48, onPressed: () => Navigator.pop(context)),
                const Spacer(),
                HeartButton('dest:${d.id}', size: 48),
              ]),
            ),
            if (gallery.length > 1)
              Positioned(
                left: 20,
                bottom: 40,
                child: Row(children: [
                  for (final g in gallery)
                    GestureDetector(
                      onTap: () => setState(() => _main = g),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: g == _main ? WColors.white : Colors.transparent, width: 2),
                        ),
                        child: Photo(g, width: 54, height: 54, radius: 12),
                      ),
                    ),
                ]),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                height: 28,
                decoration: const BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              ),
            ),
          ]),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Overline(d.country.of(context), color: WColors.coral),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: Text(d.name.of(context), style: WText.h1.copyWith(fontSize: 34))),
                RatingLabel(d.rating),
              ]),
              const SizedBox(height: 4),
              Text(d.tagline.of(context), style: WText.body.copyWith(fontSize: 17, color: WColors.muted)),
              const SizedBox(height: 16),
              Text(d.description.of(context), style: WText.body.copyWith(fontSize: 16)),
              const SizedBox(height: 16),
              Row(children: [
                TagPill(d.type.of(context)),
                const SizedBox(width: 8),
                for (final c in d.categories) Padding(padding: const EdgeInsets.only(right: 8), child: TagPill(context.t('cat.$c'), background: WColors.softGray)),
              ]),
              const SizedBox(height: 16),
              WCard(
                color: WColors.sand,
                child: Row(children: [
                  Text(context.t('common.from'), style: WText.label),
                  const Spacer(),
                  Text(s.money(d.priceFrom), style: WText.price.copyWith(fontSize: 26)),
                ]),
              ),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: PrimaryButton(context.t('dest.planSolo'), height: 52, onPressed: () => push(context, SoloPlannerScreen(destinationId: d.id)))),
                const SizedBox(width: 10),
                Expanded(child: OutlinePillButton(context.t('plan.flights'), height: 52, onPressed: () => push(context, const FlightSearchScreen()))),
              ]),
              if (tours.isNotEmpty) ...[
                const SizedBox(height: 28),
                Text(context.t('dest.tours'), style: WText.h2),
                const SizedBox(height: 12),
                for (final t in tours)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: TravelCard(
                      image: t.image,
                      imageHeight: 150,
                      badge: context.tp('tour.seatsLeft', {'n': t.seatsLeft}),
                      overline: t.region.of(context),
                      title: t.title.of(context),
                      subtitle: '${fmtRange(context, t.start, t.end)} · ${context.plural(t.days, 'day')}',
                      footerLabel: context.t('common.from'),
                      price: s.money(t.price),
                      onTap: () => push(context, TourDetailScreen(tour: t)),
                    ),
                  ),
              ],
              if (hotels.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(context.t('dest.stays'), style: WText.h2),
                const SizedBox(height: 12),
                for (final h in hotels)
                  TravelCard(
                    image: h.image,
                    imageHeight: 150,
                    overline: h.kind.of(context),
                    title: h.name.of(context),
                    subtitle: '${h.location.of(context)} · ${h.perk.of(context)}',
                    footerLabel: context.t('common.perNight'),
                    price: s.money(h.price),
                    onTap: () => push(context, HotelDetailScreen(hotel: h)),
                  ),
              ],
            ]),
          ),
        ),
      ]),
    );
  }
}

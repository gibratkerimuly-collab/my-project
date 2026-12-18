import 'dart:convert';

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
import '../explore/filters_sheet.dart';
import '../hotels/hotel_screens.dart';
import '../planner/planner_screens.dart';
import '../profile/settings_screens.dart';
import '../tours/tour_screens.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting(BuildContext c) {
    final h = DateTime.now().hour;
    if (h < 12) return c.t('home.morning');
    if (h < 18) return c.t('home.afternoon');
    return c.t('home.evening');
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final top = MediaQuery.paddingOf(context).top;
    final initials = s.userName
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final collection = [
      (3, 'tokyo'),
      (6, 'swiss'),
      (9, 'santorini'),
    ];

    return Stack(children: [
      ListView(
        padding: EdgeInsets.only(top: top + 12, bottom: 110),
        children: [
          // Header
          Padding(
            padding: kScreenPad,
            child: Row(children: [
              Expanded(child: Overline(context.t('home.edit'))),
              CircleIconButton(Icons.notifications_none,
                  size: 52,
                  showDot: true,
                  onPressed: () => push(context, const NotificationsScreen())),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => s.goTab(4),
                child: CircleAvatar(
                  radius: 26,
                  backgroundColor: WColors.sand,
                  backgroundImage: s.userAvatar == null
                      ? null
                      : MemoryImage(base64Decode(s.userAvatar!)),
                  child: s.userAvatar != null
                      ? null
                      : Text(initials.isEmpty ? '?' : initials,
                          style: WText.h3.copyWith(color: WColors.deepBlue)),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Text('${_greeting(context)}, ${s.userName}',
                style: WText.h1.copyWith(fontSize: 30)),
          ),
          // Search
          Padding(
            padding: kScreenPad,
            child: Container(
              padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
              decoration: BoxDecoration(
                  color: WColors.white,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: WColors.border)),
              child: Row(children: [
                Expanded(
                  child: InkWell(
                    onTap: () => push(context, const SearchScreen()),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(children: [
                        const Icon(Icons.search, color: WColors.deepBlue),
                        const SizedBox(width: 12),
                        Expanded(
                            child: Text(context.t('home.where'),
                                style: WText.body.copyWith(
                                    color: WColors.muted, fontSize: 17))),
                      ]),
                    ),
                  ),
                ),
                Material(
                  color: WColors.ivory,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => showFiltersSheet(context),
                    child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(Icons.tune, color: WColors.deepBlue)),
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 20),
          // Hero
          Padding(
            padding: kScreenPad,
            child: SizedBox(
              height: 400,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Stack(fit: StackFit.expand, children: [
                  Image.asset(img.maldives, fit: BoxFit.cover),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            WColors.scrimTop,
                            WColors.scrimTop,
                            WColors.scrimBottom
                          ],
                          stops: [
                            0,
                            0.35,
                            1
                          ]),
                    ),
                  ),
                  Positioned(
                      left: 20,
                      top: 20,
                      child: TagPill(context.t('home.island'), fontSize: 14)),
                  Positioned(
                    left: 20,
                    right: 20,
                    bottom: 20,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(upper(context.t('home.heroTitle')),
                              style:
                                  WText.display.copyWith(color: WColors.white)),
                          const SizedBox(height: 8),
                          Text(context.t('home.heroBody'),
                              style: WText.body.copyWith(
                                  color: WColors.white, fontSize: 17)),
                          const SizedBox(height: 16),
                          PrimaryButton(context.t('home.explore'),
                              expand: false, onPressed: () => s.goTab(1)),
                        ]),
                  ),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 28),
          // 2027 Collection
          Padding(
            padding: kScreenPad,
            child: SectionHeader(
                overline: context.t('home.yearAhead'),
                title: context.t('home.collection'),
                arrowButton: true,
                onAction: () => push(context, const GroupToursScreen())),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: kScreenPad,
              itemCount: collection.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final d = destinationById(collection[i].$2);
                return PhotoTile(
                  width: 168,
                  height: 210,
                  image: d.image,
                  tag: monthTag(context, collection[i].$1),
                  overline: d.country.of(context),
                  title: d.name.of(context),
                  onTap: () =>
                      push(context, DestinationDetailScreen(destination: d)),
                );
              },
            ),
          ),
          const SizedBox(height: 14),
          ChipRow(
            labels: [for (final c in kCategories) context.t('cat.$c')],
            selected: null,
            onSelect: (i) => s.goTab(1, category: kCategories[i]),
          ),
          const SizedBox(height: 28),
          // Trending
          Padding(
            padding: kScreenPad,
            child: SectionHeader(
                overline: context.t('home.mostLoved'),
                title: context.t('home.trending'),
                action: context.t('common.viewAll'),
                onAction: () => s.goTab(1)),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 210,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: kScreenPad,
              clipBehavior: Clip.none,
              itemCount: 4,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) {
                final d = [
                  kDestinations[0],
                  kDestinations[1],
                  kDestinations[2],
                  kDestinations[3]
                ][i];
                return Align(
                  alignment: Alignment.topCenter,
                  child: TrendingCard(
                    image: d.image,
                    name: d.name.of(context),
                    country: d.country.of(context),
                    rating: d.rating,
                    heart: HeartButton('dest:${d.id}', size: 36),
                    onTap: () =>
                        push(context, DestinationDetailScreen(destination: d)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          // Group tours
          Padding(
            padding: kScreenPad,
            child: SectionHeader(
                overline: context.t('home.smallGroups'),
                title: context.t('home.groupTours'),
                action: context.t('common.viewAll'),
                onAction: () => push(context, const GroupToursScreen())),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 420,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              clipBehavior: Clip.none,
              itemCount: kTours.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) {
                final t = kTours[i];
                return TravelCard(
                  width: 300,
                  image: t.image,
                  imageHeight: 170,
                  badge: context.tp('tour.seatsLeft', {'n': t.seatsLeft}),
                  overline: context.t('home.guided'),
                  title: t.title.of(context),
                  subtitle:
                      '${fmtRange(context, t.start, t.end)} · ${context.plural(t.days, 'day')}',
                  footerLabel: context.t('common.from'),
                  price: s.money(t.price),
                  onTap: () => push(context, TourDetailScreen(tour: t)),
                );
              },
            ),
          ),
          // Luxury cruises
          Padding(
            padding: kScreenPad,
            child: SectionHeader(
                overline: context.t('home.deck'),
                title: context.t('home.cruises'),
                action: context.t('common.viewAll'),
                onAction: () => push(context, const CruisesScreen())),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: kScreenPad,
            child: Builder(builder: (_) {
              final c = kCruises.first;
              return TravelCard(
                image: c.image,
                imageHeight: 170,
                overline: context.t('home.medCruise'),
                title: context.t('home.greekIsles'),
                subtitle:
                    '${context.plural(c.nights, 'night')} · ${c.departure.of(context)}',
                footerLabel: context.t('common.from'),
                price: s.money(c.price),
                onTap: () => push(context, CruiseDetailScreen(cruise: c)),
              );
            }),
          ),
          const SizedBox(height: 28),
          // Solo
          Padding(
            padding: kScreenPad,
            child: SectionHeader(
                overline: context.t('home.ownPace'),
                title: context.t('home.solo')),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: kScreenPad,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: WColors.sand, borderRadius: BorderRadius.circular(28)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(context.t('home.planJourney'),
                              style: WText.h2)),
                      const Icon(Icons.flight, color: WColors.coral, size: 28),
                    ]),
                    const SizedBox(height: 8),
                    Text(context.t('home.planBody'), style: WText.body),
                    const SizedBox(height: 16),
                    PrimaryButton(context.t('home.planTrip'),
                        expand: false,
                        onPressed: () =>
                            push(context, const SoloPlannerScreen())),
                  ]),
            ),
          ),
          const SizedBox(height: 24),
          // Exclusive
          Padding(
            padding: kScreenPad,
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                  color: WColors.deepBlue,
                  borderRadius: BorderRadius.circular(28)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text(context.t('home.exclusive'),
                              style: WText.h2.copyWith(color: WColors.white))),
                      TagPill(context.t('home.limited'), fontSize: 11),
                    ]),
                    const SizedBox(height: 10),
                    Text(context.t('home.saveTitle'),
                        style: WText.h3
                            .copyWith(color: WColors.white, fontSize: 20)),
                    const SizedBox(height: 6),
                    Text(context.t('home.saveBody'),
                        style: WText.body.copyWith(color: WColors.sand)),
                    const SizedBox(height: 14),
                    ArrowTextButton(context.t('home.seeOffers'),
                        color: WColors.white,
                        size: 16,
                        onPressed: () => showOffersSheet(context)),
                  ]),
            ),
          ),
          const SizedBox(height: 28),
          // Recommended
          Padding(
            padding: kScreenPad,
            child: SectionHeader(
                overline: context.t('home.nextTrip'),
                title: context.t('home.recommended'),
                action: context.t('common.viewAll'),
                onAction: () => push(context, const HotelResultsScreen())),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 400,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              clipBehavior: Clip.none,
              itemCount: kHotels.length,
              separatorBuilder: (_, __) => const SizedBox(width: 14),
              itemBuilder: (_, i) {
                final h = kHotels[i];
                return TravelCard(
                  width: 300,
                  image: h.image,
                  imageHeight: 150,
                  overline: h.kind.of(context),
                  title: h.name.of(context),
                  subtitle: '${h.location.of(context)} · ${h.perk.of(context)}',
                  footerLabel: context.t('common.perNight'),
                  price: s.money(h.price),
                  onTap: () => push(context, HotelDetailScreen(hotel: h)),
                );
              },
            ),
          ),
        ],
      ),
      // AI Planner floating button
      Positioned(
        right: 20,
        bottom: 20,
        child: Material(
          color: WColors.coral,
          shape: const StadiumBorder(),
          elevation: 6,
          shadowColor: WColors.shadow,
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: () => push(context, const AiPlannerScreen()),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.auto_awesome_outlined,
                    color: WColors.white, size: 20),
                const SizedBox(width: 8),
                Text(context.t('home.aiPlanner'),
                    style: WText.label.copyWith(
                        color: WColors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600)),
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}

void showOffersSheet(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ctx.t('home.exclusive'), style: WText.h1),
            const SizedBox(height: 6),
            Text(ctx.t('offers.hint'), style: WText.bodyMuted),
            const SizedBox(height: 16),
            for (final o in kOffers) ...[
              WCard(
                color: WColors.ivory,
                child: Row(children: [
                  Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(o.title.of(ctx), style: WText.h3),
                          Text(o.detail.of(ctx),
                              style: WText.label
                                  .copyWith(fontWeight: FontWeight.w400)),
                        ]),
                  ),
                  TagPill(o.code,
                      background: WColors.deepBlue, color: WColors.white),
                ]),
              ),
              const SizedBox(height: 10),
            ],
          ]),
    ),
  );
}

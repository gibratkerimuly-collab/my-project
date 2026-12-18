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
import '../booking/checkout_screen.dart';

class CruisesScreen extends StatefulWidget {
  const CruisesScreen({super.key});
  @override
  State<CruisesScreen> createState() => _CruisesScreenState();
}

class _CruisesScreenState extends State<CruisesScreen> {
  int _region = 0;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final region = kCruiseRegions[_region];
    final list = kCruises.where((c) => c.region == region).toList();
    final regionName = context.t('cruise.$region');

    return Scaffold(
      appBar: WAppBar(context.t('cruise.title'), trailing: Icons.directions_boat_outlined),
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Photo(list.first.image, key: ValueKey(region), height: 170, width: double.infinity, radius: 24),
        ),
        const SizedBox(height: 14),
        ScreenIntro(
          overline: context.t('cruise.sailings'),
          title: context.t('cruise.title'),
          subtitle: context.t('cruise.$region.blurb'),
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 40,
          child: ListView(scrollDirection: Axis.horizontal, children: [
            for (var i = 0; i < kCruiseRegions.length; i++)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: WChip(context.t('cruise.${kCruiseRegions[i]}'), selected: _region == i, onTap: () => setState(() => _region = i)),
              ),
          ]),
        ),
        const SizedBox(height: 18),
        Text(context.tp('cruise.departures', {'r': regionName}), style: WText.h2),
        const SizedBox(height: 12),
        for (final c in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TravelCard(
              image: c.image,
              imageHeight: 190,
              overline: '${fmtRange(context, c.start, c.end)} · ${context.plural(c.nights, 'night')}',
              title: c.name.of(context),
              subtitle: c.ports.of(context),
              footerLabel: context.t('cruise.fromPerGuest'),
              price: s.money(c.price, code: true),
              onTap: () => push(context, CruiseDetailScreen(cruise: c)),
            ),
          ),
      ]),
    );
  }
}

class CruiseDetailScreen extends StatefulWidget {
  final Cruise cruise;
  const CruiseDetailScreen({super.key, required this.cruise});
  @override
  State<CruiseDetailScreen> createState() => _CruiseDetailScreenState();
}

class _CruiseDetailScreenState extends State<CruiseDetailScreen> {
  int _cabin = 0;

  @override
  Widget build(BuildContext context) {
    final c = widget.cruise;
    final s = context.watch<AppState>();
    final cabin = c.cabins[_cabin];
    final amenities = [
      (Icons.pool, context.t('cruise.pool')),
      (Icons.restaurant, context.t('cruise.dining')),
      (Icons.spa_outlined, context.t('cruise.spa')),
    ];

    return Scaffold(
      appBar: WAppBar(context.t('cruise.detail'), trailing: Icons.directions_boat_outlined),
      bottomNavigationBar: PriceCtaBar(
        price: s.money(cabin.price, code: true),
        caption: context.t('cruise.perGuest'),
        action: context.t('cruise.book'),
        onPressed: () {
          s.startDraft(BookingDraft(
            kind: LText('CRUISE · ${cabin.name.en.toUpperCase()}', 'КРУИЗ · ${cabin.name.ru.toUpperCase()}', 'КРУИЗ · ${cabin.name.kk.toUpperCase()}'),
            title: c.name,
            destination: c.fullRoute,
            image: c.image,
            start: c.start,
            end: c.end,
            base: cabin.price,
            taxes: 120,
            hasFlight: false,
            hasHotel: false,
          ));
          push(context, const CheckoutScreen());
        },
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        Overline('${context.t('cruise.${c.region}')} / ${context.plural(c.nights, 'night')}', color: WColors.coral),
        const SizedBox(height: 6),
        Text(c.name.of(context), style: WText.h1.copyWith(fontSize: 34)),
        const SizedBox(height: 6),
        Text('${fmtRange(context, c.start, c.end)} · ${c.departure.of(context)}', style: WText.body.copyWith(fontSize: 17, color: WColors.muted)),
        const SizedBox(height: 18),
        WCard(
          radius: 24,
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(context.tp('cruise.route', {'n': c.name.of(context).split(' ').first}), style: WText.h2),
            const SizedBox(height: 10),
            if (c.routeMap != null)
              ClipRRect(borderRadius: BorderRadius.circular(14), child: Image.asset(c.routeMap!, width: double.infinity, fit: BoxFit.cover))
            else
              Container(
                height: 90,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(color: const Color(0xFFE4ECEF), borderRadius: BorderRadius.circular(14)),
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var i = 0; i < c.fullRoute.en.split(' → ').length; i++) ...[
                    if (i > 0) Expanded(child: Container(height: 2, color: WColors.coral)),
                    Container(width: 16, height: 16, decoration: BoxDecoration(color: WColors.coral, shape: BoxShape.circle, border: Border.all(color: WColors.white, width: 3))),
                  ],
                ]),
              ),
            const SizedBox(height: 10),
            Text(c.fullRoute.of(context), style: WText.label.copyWith(fontSize: 15)),
          ]),
        ),
        const SizedBox(height: 22),
        Text(context.t('cruise.chooseCabin'), style: WText.h2),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, box) {
          final w = (box.maxWidth - 12) / 2;
          return Wrap(spacing: 12, runSpacing: 12, children: [
            for (var i = 0; i < c.cabins.length; i++)
              GestureDetector(
                onTap: () => setState(() => _cabin = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: w,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: WColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _cabin == i ? WColors.coral : WColors.border, width: _cabin == i ? 1.6 : 1),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(c.cabins[i].name.of(context), style: WText.label.copyWith(fontSize: 15))),
                      if (_cabin == i) const Icon(Icons.check, size: 18, color: WColors.coral),
                    ]),
                    const SizedBox(height: 6),
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(s.money(c.cabins[i].price, code: true), style: WText.h2)),
                    const SizedBox(height: 6),
                    Text(_cabin == i ? context.t('common.selected') : c.cabins[i].note.of(context),
                        style: WText.label.copyWith(fontSize: 15, color: _cabin == i ? WColors.coral : WColors.deepBlue)),
                  ]),
                ),
              ),
          ]);
        }),
        const SizedBox(height: 22),
        Text(context.t('cruise.amenities'), style: WText.h2),
        const SizedBox(height: 12),
        Wrap(spacing: 10, runSpacing: 10, children: [
          for (final a in amenities)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(14)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(a.$1, size: 22),
                const SizedBox(width: 8),
                Text(a.$2, style: WText.label.copyWith(fontSize: 16)),
              ]),
            ),
        ]),
        const SizedBox(height: 14),
        Text(context.t('demo.priceNote'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

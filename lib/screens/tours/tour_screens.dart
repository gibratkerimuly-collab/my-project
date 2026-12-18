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

// ---------------------------------------------------------------------------
// Group tours list
// ---------------------------------------------------------------------------
class GroupToursScreen extends StatefulWidget {
  const GroupToursScreen({super.key});
  @override
  State<GroupToursScreen> createState() => _GroupToursScreenState();
}

class _GroupToursScreenState extends State<GroupToursScreen> {
  int? _month; // 3, 6, 9 ...
  String _duration = 'all';
  String _price = 'all';

  Widget _drop<T>(String label, T value, T allValue, List<(T, String)> options, ValueChanged<T> onSel) {
    final cur = options.firstWhere((o) => o.$1 == value, orElse: () => options.first);
    return Expanded(
      child: PopupMenuButton<T>(
        onSelected: onSel,
        color: WColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        itemBuilder: (_) => [
          for (final o in options)
            PopupMenuItem<T>(value: o.$1, child: Text(o.$2, style: WText.body.copyWith(fontWeight: o.$1 == value ? FontWeight.w700 : FontWeight.w400))),
        ],
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: value == allValue ? WColors.white : WColors.deepBlue,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(children: [
            Expanded(
              child: Text(value == allValue ? label : cur.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: WText.label.copyWith(fontSize: 15, color: value == allValue ? WColors.deepBlue : WColors.white)),
            ),
            Icon(Icons.keyboard_arrow_down, color: value == allValue ? WColors.deepBlue : WColors.white),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    var tours = kTours.where((t) {
      if (_month != null && t.start.month != _month) return false;
      if (_duration == 'short' && t.days > 8) return false;
      if (_duration == 'long' && t.days <= 8) return false;
      if (_price == 'low' && t.price > 2300) return false;
      if (_price == 'high' && t.price <= 2300) return false;
      return true;
    }).toList();

    return Scaffold(
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: SafeArea(
        bottom: false,
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 24), children: [
          Row(children: [
            CircleIconButton(Icons.arrow_back, size: 52, onPressed: () => Navigator.pop(context)),
            const SizedBox(width: 12),
            Overline(context.t('tours.collection')),
          ]),
          const SizedBox(height: 20),
          Text(upper(context.t('tours.title')), style: WText.display.copyWith(fontSize: 44, height: 1.05)),
          const SizedBox(height: 8),
          Text(context.t('tours.sub'), style: WText.body.copyWith(fontSize: 18)),
          const SizedBox(height: 18),
          Row(children: [
            _drop<int?>(context.t('tours.month'), _month, null,
                [(null, context.t('filters.any')), for (final m in {for (final t in kTours) t.start.month}) (m, monthTag(context, m))],
                (v) => setState(() => _month = v)),
            const SizedBox(width: 10),
            _drop<String>(context.t('tours.duration'), _duration, 'all', [
              ('all', context.t('filters.any')),
              ('short', context.tp('tours.upTo', {'n': 8})),
              ('long', context.tp('tours.over', {'n': 8})),
            ], (v) => setState(() => _duration = v)),
            const SizedBox(width: 10),
            _drop<String>(context.t('tours.price'), _price, 'all', [
              ('all', context.t('filters.any')),
              ('low', '≤ ${s.money(2300)}'),
              ('high', '> ${s.money(2300)}'),
            ], (v) => setState(() => _price = v)),
          ]),
          const SizedBox(height: 16),
          Text(context.tp('tours.count', {'n': tours.length}), style: WText.label.copyWith(fontSize: 15)),
          const SizedBox(height: 14),
          if (tours.isEmpty) EmptyState(icon: Icons.filter_alt_off_outlined, title: context.t('search.none'), body: context.t('tours.noneBody')),
          for (final t in tours)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Container(
                decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(28), boxShadow: kSoftShadow),
                child: Column(children: [
                  TravelCard(
                    image: t.image,
                    imageHeight: 190,
                    badge: context.tp('tour.seatsLeft', {'n': t.seatsLeft}),
                    badgeDark: t.seatsLeft > 5,
                    overline: t.region.of(context),
                    title: t.title.of(context),
                    subtitle: '${fmtRange(context, t.start, t.end)} · ${context.plural(t.days, 'day')}',
                    footerLabel: context.t('common.from'),
                    price: s.money(t.price),
                    onTap: () => push(context, TourDetailScreen(tour: t)),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    child: Row(children: [
                      ClipOval(child: Image.asset(t.guide.image, width: 48, height: 48, fit: BoxFit.cover)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(t.guide.name, style: WText.label.copyWith(fontSize: 15)),
                          Text(t.guide.role.of(context), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
                        ]),
                      ),
                      PrimaryButton(context.t('tours.view'), expand: false, height: 48, onPressed: () => push(context, TourDetailScreen(tour: t))),
                    ]),
                  ),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Tour detail
// ---------------------------------------------------------------------------
class TourDetailScreen extends StatefulWidget {
  final Tour tour;
  const TourDetailScreen({super.key, required this.tour});
  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  int _page = 0;
  int? _openDay;
  int? _openFaq;

  void _book() {
    final t = widget.tour;
    final s = context.read<AppState>();
    s.startDraft(BookingDraft(
      kind: const LText('SMALL GROUP TOUR', 'ТУР В МИНИ-ГРУППЕ', 'ШАҒЫН ТОППЕН ТУР'),
      title: t.title,
      destination: destinationById(t.destinationId).country,
      image: t.image,
      start: t.start,
      end: t.end,
      base: t.price,
      flights: 640,
      taxes: 140,
      tourId: t.id,
      hasFlight: true,
    ));
    push(context, const CheckoutScreen());
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tour;
    final s = context.watch<AppState>();
    final top = MediaQuery.paddingOf(context).top;

    Widget expandable({required bool open, required VoidCallback onTap, required Widget head, required Widget body}) => Container(
          margin: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(18)),
          child: Column(children: [
            InkWell(borderRadius: BorderRadius.circular(18), onTap: onTap, child: Padding(padding: const EdgeInsets.all(16), child: head)),
            AnimatedCrossFade(
              duration: const Duration(milliseconds: 200),
              crossFadeState: open ? CrossFadeState.showSecond : CrossFadeState.showFirst,
              firstChild: const SizedBox(width: double.infinity),
              secondChild: Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Align(alignment: Alignment.centerLeft, child: body)),
            ),
          ]),
        );

    return Scaffold(
      bottomNavigationBar: PriceCtaBar(
          price: '${context.t('common.from')} ${s.money(t.price)}',
          caption: context.t('common.perTraveler'),
          action: context.t('tour.bookNow'),
          onPressed: _book),
      body: ListView(padding: EdgeInsets.zero, children: [
        // Gallery
        SizedBox(
          height: 360,
          child: Stack(children: [
            PageView.builder(
              itemCount: t.gallery.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (_, i) => Image.asset(t.gallery[i], fit: BoxFit.cover, width: double.infinity),
            ),
            const IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x66263746), Color(0x00263746)], stops: [0, 0.35]),
                ),
                child: SizedBox.expand(),
              ),
            ),
            Positioned(
              top: top + 8,
              left: 20,
              right: 20,
              child: Row(children: [
                CircleIconButton(Icons.arrow_back, size: 48, onPressed: () => Navigator.pop(context)),
                const Spacer(),
                HeartButton('tour:${t.id}', size: 48),
              ]),
            ),
            Positioned(
              bottom: 30,
              left: 0,
              right: 0,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < t.gallery.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 30 : 8,
                    height: 8,
                    decoration: BoxDecoration(color: i == _page ? WColors.white : const Color(0x99FFFFFF), borderRadius: BorderRadius.circular(4)),
                  ),
              ]),
            ),
          ]),
        ),
        Transform.translate(
          offset: const Offset(0, -22),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            decoration: const BoxDecoration(color: WColors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                TagPill(t.season.of(context)),
                const Spacer(),
                TagPill(context.tp('tour.seatsLeft', {'n': t.seatsLeft})),
              ]),
              const SizedBox(height: 14),
              Text(t.title.of(context), style: WText.h1.copyWith(fontSize: 32)),
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.location_on_outlined, size: 22),
                const SizedBox(width: 8),
                Expanded(child: Text(t.route.of(context), style: WText.body.copyWith(fontSize: 17))),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                RatingLabel(t.rating, reviews: t.reviewCount),
                const Spacer(),
                Text('${context.t('common.from')} ${s.money(t.price)}', style: WText.h3.copyWith(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  Expanded(child: Text(fmtRange(context, t.start, t.end), style: WText.label.copyWith(fontSize: 14))),
                  Text('${context.plural(t.days, 'day')} · ${context.tp('tour.max', {'n': t.maxGroup})}', style: WText.label.copyWith(fontSize: 14)),
                ]),
              ),
            ]),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -22),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const SizedBox(height: 8),
              Text(context.t('tour.experience'), style: WText.h2),
              const SizedBox(height: 10),
              Text(t.description.of(context), style: WText.body.copyWith(fontSize: 17, height: 1.5)),
              const SizedBox(height: 24),
              Text(context.t('tour.highlights'), style: WText.h2),
              const SizedBox(height: 10),
              for (var i = 0; i < t.highlights.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: WCard(
                    padding: const EdgeInsets.all(14),
                    radius: 16,
                    child: Row(children: [
                      Container(
                        width: 38,
                        height: 38,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(10)),
                        child: Text('0${i + 1}', style: WText.label.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(t.highlights[i].of(context), style: WText.body.copyWith(fontSize: 16))),
                    ]),
                  ),
                ),
              const SizedBox(height: 18),
              Text(context.t('tour.itinerary'), style: WText.h2),
              const SizedBox(height: 10),
              for (var i = 0; i < t.itinerary.length; i++)
                expandable(
                  open: _openDay == i,
                  onTap: () => setState(() => _openDay = _openDay == i ? null : i),
                  head: Row(children: [
                    Container(
                      width: 46,
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(10)),
                      child: Column(children: [
                        Text(context.t('common.day'), style: WText.caption.copyWith(fontSize: 10)),
                        Text('${i + 1}'.padLeft(2, '0'), style: WText.h3),
                      ]),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(t.itinerary[i].title.of(context), style: WText.h3)),
                    Icon(_openDay == i ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down),
                  ]),
                  body: Text(t.itinerary[i].detail.of(context), style: WText.body),
                ),
              const SizedBox(height: 14),
              Text(context.t('tour.accommodation'), style: WText.h2),
              const SizedBox(height: 10),
              WCard(
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.bed_outlined),
                  const SizedBox(width: 12),
                  Expanded(child: Text(t.accommodation.of(context), style: WText.body)),
                ]),
              ),
              const SizedBox(height: 24),
              Text(context.t('tour.guide'), style: WText.h2),
              const SizedBox(height: 10),
              WCard(
                child: Row(children: [
                  ClipOval(child: Image.asset(t.guide.image, width: 60, height: 60, fit: BoxFit.cover)),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t.guide.name, style: WText.h3),
                      Text(t.guide.role.of(context), style: WText.label.copyWith(color: WColors.muted)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 24),
              Text(context.t('tour.buddy'), style: WText.h2),
              const SizedBox(height: 6),
              Text(context.t('tour.buddySub'), style: WText.bodyMuted),
              const SizedBox(height: 10),
              for (final b in const [('Dana', 'D'), ('Timur', 'T')])
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: WCard(
                    padding: const EdgeInsets.all(14),
                    radius: 16,
                    child: Row(children: [
                      CircleAvatar(radius: 22, backgroundColor: WColors.sage, child: Text(b.$2, style: WText.h3.copyWith(color: WColors.white))),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(b.$1, style: WText.h3),
                          Text(context.t('tour.buddyLooking'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
                        ]),
                      ),
                      Builder(builder: (_) {
                        final key = '${t.id}:${b.$1}';
                        final req = s.requestedBuddies.contains(key);
                        return req
                            ? PrimaryButton(context.t('tour.requested'), expand: false, dark: true, height: 44, onPressed: () => s.toggleBuddyRequest(key))
                            : OutlinePillButton(context.t('tour.connect'), expand: false, height: 44, onPressed: () => s.toggleBuddyRequest(key));
                      }),
                    ]),
                  ),
                ),
              const SizedBox(height: 20),
              Text('${context.t('tour.reviews')} · ${t.rating.toStringAsFixed(1)} / 5', style: WText.h2),
              const SizedBox(height: 10),
              for (final r in t.reviews)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: WCard(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('“${r.text.of(context)}”', style: WText.body.copyWith(fontSize: 17)),
                      const SizedBox(height: 8),
                      Text('${r.author} · ${r.when.of(context)}', style: WText.label),
                    ]),
                  ),
                ),
              const SizedBox(height: 16),
              Text(context.t('tour.faq'), style: WText.h2),
              const SizedBox(height: 10),
              for (var i = 0; i < kTourFaq.length; i++)
                expandable(
                  open: _openFaq == i,
                  onTap: () => setState(() => _openFaq = _openFaq == i ? null : i),
                  head: Row(children: [
                    Expanded(child: Text(kTourFaq[i].q.of(context), style: WText.h3.copyWith(fontSize: 16))),
                    Icon(_openFaq == i ? Icons.remove : Icons.add),
                  ]),
                  body: Text(kTourFaq[i].a.of(context), style: WText.body),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}

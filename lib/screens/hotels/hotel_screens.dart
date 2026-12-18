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

/// Hotel search parameters shared with results and detail.
class HotelQuery {
  final String? destinationId; // null = flexible
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final int rooms;
  const HotelQuery({this.destinationId, required this.checkIn, required this.checkOut, this.guests = 2, this.rooms = 1});
  int get nights {
    final n = checkOut.difference(checkIn).inDays;
    return n < 1 ? 1 : n;
  }
}

final _defaultQuery = HotelQuery(checkIn: DateTime(2027, 5, 16), checkOut: DateTime(2027, 5, 21));

class HotelSearchScreen extends StatefulWidget {
  const HotelSearchScreen({super.key});
  @override
  State<HotelSearchScreen> createState() => _HotelSearchScreenState();
}

class _HotelSearchScreenState extends State<HotelSearchScreen> {
  String? _dest;
  DateTime _in = DateTime(2027, 5, 16);
  DateTime _out = DateTime(2027, 5, 21);
  int _guests = 2;
  int _rooms = 1;

  Future<void> _pickDest() async {
    final r = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(20), children: [
          Text(ctx.t('hotels.destination'), style: WText.h2),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(ctx.t('hotels.flexible'), style: WText.body.copyWith(fontSize: 17)),
            trailing: _dest == null ? const Icon(Icons.check) : null,
            onTap: () => Navigator.pop(ctx, ''),
          ),
          for (final d in kDestinations)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${d.name.of(ctx)}, ${d.country.of(ctx)}', style: WText.body.copyWith(fontSize: 17)),
              trailing: _dest == d.id ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(ctx, d.id),
            ),
        ]),
      ),
    );
    if (r != null) setState(() => _dest = r.isEmpty ? null : r);
  }

  Future<void> _pickDate(bool checkIn) async {
    final d = await showDatePicker(
      context: context,
      initialDate: checkIn ? _in : _out,
      firstDate: checkIn ? DateTime.now() : _in.add(const Duration(days: 1)),
      lastDate: DateTime(2028, 12, 31),
    );
    if (d == null) return;
    setState(() {
      if (checkIn) {
        _in = d;
        if (!_out.isAfter(d)) _out = d.add(const Duration(days: 1));
      } else {
        _out = d;
      }
    });
  }

  Future<void> _pickGuests() async {
    var g = _guests, r = _rooms;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ctx.t('hotels.guestsRooms'), style: WText.h2),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Text(ctx.t('hotels.guests'), style: WText.body.copyWith(fontSize: 17))),
                QtyStepper(value: g, max: 12, onChanged: (v) => set(() => g = v)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(ctx.t('hotels.rooms'), style: WText.body.copyWith(fontSize: 17))),
                QtyStepper(value: r, max: 6, onChanged: (v) => set(() => r = v)),
              ]),
              const SizedBox(height: 20),
              PrimaryButton(ctx.t('common.done'), onPressed: () => Navigator.pop(ctx)),
            ]),
          ),
        ),
      ),
    );
    setState(() {
      _guests = g;
      _rooms = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final destText = _dest == null ? context.t('hotels.flexible') : destinationById(_dest!).name.of(context);
    return Scaffold(
      appBar: WAppBar(context.t('hotels.title'), trailing: Icons.bed_outlined),
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        Photo(img.maldives, height: 160, width: double.infinity, radius: 24),
        const SizedBox(height: 14),
        ScreenIntro(overline: context.t('hotels.stays'), title: context.t('hotels.find'), subtitle: context.t('hotels.sub')),
        const SizedBox(height: 14),
        WCard(
          radius: 24,
          child: Column(children: [
            SelectField(label: context.t('hotels.destination'), value: destText, onTap: _pickDest),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: SelectField(label: context.t('hotels.checkIn'), value: fmtDate(context, _in), onTap: () => _pickDate(true))),
              const SizedBox(width: 12),
              Expanded(child: SelectField(label: context.t('hotels.checkOut'), value: fmtDate(context, _out), onTap: () => _pickDate(false))),
            ]),
            const SizedBox(height: 14),
            SelectField(
                label: context.t('hotels.guestsRooms'),
                value: '${context.plural(_guests, 'guest')} · ${context.plural(_rooms, 'room')}',
                onTap: _pickGuests),
          ]),
        ),
        const SizedBox(height: 14),
        PrimaryButton(context.t('hotels.search'), onPressed: () {
          push(context, HotelResultsScreen(query: HotelQuery(destinationId: _dest, checkIn: _in, checkOut: _out, guests: _guests, rooms: _rooms)));
        }),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
class HotelResultsScreen extends StatefulWidget {
  final HotelQuery? query;
  const HotelResultsScreen({super.key, this.query});
  @override
  State<HotelResultsScreen> createState() => _HotelResultsScreenState();
}

class _HotelResultsScreenState extends State<HotelResultsScreen> {
  int _filter = 0; // recommended, beachfront, spa

  @override
  Widget build(BuildContext context) {
    final q = widget.query ?? _defaultQuery;
    final s = context.watch<AppState>();
    var list = kHotels.where((h) => q.destinationId == null || h.destinationId == q.destinationId).toList();
    if (_filter == 1) list = list.where((h) => h.tags.contains('beachfront')).toList();
    if (_filter == 2) list = list.where((h) => h.tags.contains('spa')).toList();
    if (_filter == 0) list.sort((a, b) => b.rating.compareTo(a.rating));

    return Scaffold(
      appBar: WAppBar(context.t('hotels.results'), trailing: Icons.bed_outlined),
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        Overline('${fmtRange(context, q.checkIn, q.checkOut)} · ${context.plural(q.guests, 'guest')}', color: WColors.coral),
        const SizedBox(height: 6),
        Text(context.t('hotels.luxury'), style: WText.h1.copyWith(fontSize: 32)),
        const SizedBox(height: 14),
        ChipRow(
          padding: EdgeInsets.zero,
          labels: [context.t('hotels.recommended'), context.t('hotels.beachfront'), context.t('hotels.spa')],
          selected: _filter,
          onSelect: (i) => setState(() => _filter = i),
        ),
        const SizedBox(height: 16),
        if (list.isEmpty) EmptyState(icon: Icons.bed_outlined, title: context.t('search.none'), body: context.t('search.noneBody')),
        for (final h in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: WCard(
              padding: EdgeInsets.zero,
              radius: 24,
              shadow: true,
              onTap: () => push(context, HotelDetailScreen(hotel: h, query: q)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Stack(children: [
                  Photo(h.image, height: 200, width: double.infinity, borderRadius: const BorderRadius.vertical(top: Radius.circular(24))),
                  Positioned(right: 12, top: 12, child: HeartButton('hotel:${h.id}', size: 44)),
                ]),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(h.name.of(context), style: WText.h2)),
                      TagPill('★ ${h.rating.toStringAsFixed(1)}'),
                    ]),
                    const SizedBox(height: 4),
                    Text(h.location.of(context), style: WText.body.copyWith(fontSize: 16)),
                    const SizedBox(height: 10),
                    Row(children: [
                      const Icon(Icons.wifi, size: 20),
                      const SizedBox(width: 10),
                      const Icon(Icons.pool, size: 20),
                      const SizedBox(width: 10),
                      const Icon(Icons.restaurant, size: 20),
                      const Spacer(),
                      Text('${s.money(h.price, code: true)} / ${context.t('common.night')}', style: WText.label.copyWith(fontSize: 15)),
                    ]),
                  ]),
                ),
              ]),
            ),
          ),
        Text(context.t('demo.priceNote'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
class HotelDetailScreen extends StatefulWidget {
  final Hotel hotel;
  final HotelQuery? query;
  const HotelDetailScreen({super.key, required this.hotel, this.query});
  @override
  State<HotelDetailScreen> createState() => _HotelDetailScreenState();
}

class _HotelDetailScreenState extends State<HotelDetailScreen> {
  int _room = 0;
  late String _main = widget.hotel.image;

  @override
  Widget build(BuildContext context) {
    final h = widget.hotel;
    final q = widget.query ?? _defaultQuery;
    final s = context.watch<AppState>();
    final room = h.rooms[_room];
    final amenities = [
      (Icons.pool, context.t('hotels.pool')),
      (Icons.wifi, context.t('hotels.wifi')),
      (Icons.restaurant, context.t('hotels.breakfast')),
      (Icons.room_service_outlined, context.t('hotels.roomService')),
    ];
    final thumbs = [h.image, ...h.gallery.where((g) => g != h.image)].take(4).toList();

    return Scaffold(
      appBar: WAppBar(h.name.of(context), trailing: Icons.bed_outlined),
      bottomNavigationBar: PriceCtaBar(
        price: s.money(room.price, code: true),
        caption: context.t('common.perNight'),
        action: context.t('hotels.reserve'),
        onPressed: () {
          s.startDraft(BookingDraft(
            kind: const LText('HOTEL STAY', 'ПРОЖИВАНИЕ', 'ҚОНАҚҮЙДЕ ТҰРУ'),
            title: h.name,
            destination: h.location,
            image: h.image,
            start: q.checkIn,
            end: q.checkOut,
            base: room.price * q.nights,
            taxes: (room.price * q.nights * 0.1).round(),
            hasFlight: false,
          )..travelers = 1);
          push(context, const CheckoutScreen());
        },
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Photo(_main, key: ValueKey(_main), height: 230, width: double.infinity, radius: 24),
        ),
        const SizedBox(height: 10),
        Row(children: [
          for (var i = 0; i < thumbs.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _main = thumbs[i]),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: thumbs[i] == _main ? WColors.coral : Colors.transparent, width: 2),
                  ),
                  child: Photo(thumbs[i], height: 62, width: double.infinity, radius: 14),
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Text(h.name.of(context), style: WText.h1.copyWith(fontSize: 32))),
          TagPill('★ ${h.rating.toStringAsFixed(1)}', fontSize: 15),
          const SizedBox(width: 8),
          HeartButton('hotel:${h.id}', size: 40),
        ]),
        const SizedBox(height: 4),
        Text('${h.location.of(context)} · ${fmtRange(context, q.checkIn, q.checkOut)}', style: WText.body.copyWith(fontSize: 16)),
        const SizedBox(height: 20),
        Text(context.t('hotels.chooseRoom'), style: WText.h2),
        const SizedBox(height: 12),
        Row(children: [
          for (var i = 0; i < h.rooms.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(
              child: GestureDetector(
                onTap: () => setState(() => _room = i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: WColors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: _room == i ? WColors.coral : WColors.border, width: _room == i ? 1.6 : 1),
                  ),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(h.rooms[i].name.of(context), maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(fontSize: 15)),
                    const SizedBox(height: 6),
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text('${s.money(h.rooms[i].price)} / ${context.t('common.night')}', style: WText.h3.copyWith(fontWeight: FontWeight.w500))),
                    const SizedBox(height: 6),
                    Text(_room == i ? context.t('common.selected') : h.rooms[i].note.of(context),
                        style: WText.label.copyWith(fontSize: 15, color: _room == i ? WColors.coral : WColors.deepBlue)),
                  ]),
                ),
              ),
            ),
          ],
        ]),
        const SizedBox(height: 22),
        Text(context.t('hotels.amenities'), style: WText.h2),
        const SizedBox(height: 12),
        LayoutBuilder(builder: (context, box) {
          final w = (box.maxWidth - 12) / 2;
          return Wrap(spacing: 12, runSpacing: 10, children: [
            for (final a in amenities)
              Container(
                width: w,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(14)),
                child: Row(children: [
                  Icon(a.$1, size: 20),
                  const SizedBox(width: 10),
                  Expanded(child: Text(a.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(fontSize: 15))),
                ]),
              ),
          ]);
        }),
        const SizedBox(height: 18),
        WCard(
          radius: 22,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${context.t('hotels.guestReviews')} · ${h.rating.toStringAsFixed(1)} / 5', style: WText.h2),
            const SizedBox(height: 8),
            Text('“${h.review.text.of(context)}”', style: WText.body.copyWith(fontSize: 17)),
            const SizedBox(height: 8),
            Text('${h.review.author} · ${h.review.when.of(context)}', style: WText.label),
          ]),
        ),
        const SizedBox(height: 12),
        Text('${context.plural(q.nights, 'night')} · ${context.t('demo.priceNote')}', style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

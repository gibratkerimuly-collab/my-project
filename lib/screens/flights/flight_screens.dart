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

/// Search parameters carried from the search form to the results.
class FlightQuery {
  final bool roundTrip;
  final String from;
  final String to;
  final DateTime depart;
  final DateTime ret;
  final int adults;
  final int children;
  final String cabin; // economy | premium | business
  const FlightQuery(this.roundTrip, this.from, this.to, this.depart, this.ret, this.adults, this.children, this.cabin);

  int get pax => adults + children;
  double get cabinFactor => cabin == 'business' ? 2.6 : (cabin == 'premium' ? 1.5 : 1.0);
  double get routeFactor {
    // Demo pricing: keeps the Figma Almaty → Tokyo fares and scales other routes.
    const base = {'NRT': 1.0, 'CDG': 0.72, 'ATH': 0.62, 'JTR': 0.7, 'DXB': 0.42, 'MLE': 0.8, 'ZRH': 0.7, 'NQZ': 0.2, 'ALA': 0.2};
    return base[to] ?? 0.8;
  }
}

int _fare(Flight f, FlightQuery q) =>
    (f.price * q.routeFactor * q.cabinFactor * (q.roundTrip ? 1 : 0.55)).round();

// ---------------------------------------------------------------------------
class FlightSearchScreen extends StatefulWidget {
  const FlightSearchScreen({super.key});
  @override
  State<FlightSearchScreen> createState() => _FlightSearchScreenState();
}

class _FlightSearchScreenState extends State<FlightSearchScreen> {
  bool _round = true;
  String _from = 'ALA';
  String _to = 'NRT';
  DateTime _dep = DateTime(2027, 3, 26);
  DateTime _ret = DateTime(2027, 4, 5);
  int _adults = 1;
  int _children = 0;
  String _cabin = 'economy';

  Future<void> _pickAirport(bool from) async {
    final code = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(20), children: [
          Text(ctx.t(from ? 'flights.from' : 'flights.to'), style: WText.h2),
          const SizedBox(height: 8),
          for (final a in kAirports)
            if (a.code != (from ? _to : _from))
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('${a.city.of(ctx)} (${a.code})', style: WText.body.copyWith(fontSize: 17)),
                trailing: a.code == (from ? _from : _to) ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(ctx, a.code),
              ),
        ]),
      ),
    );
    if (code != null) setState(() => from ? _from = code : _to = code);
  }

  Future<void> _pickDate(bool dep) async {
    final d = await showDatePicker(
      context: context,
      initialDate: dep ? _dep : _ret,
      firstDate: dep ? DateTime.now() : _dep,
      lastDate: DateTime(2028, 12, 31),
    );
    if (d == null) return;
    setState(() {
      if (dep) {
        _dep = d;
        if (_ret.isBefore(d)) _ret = d.add(const Duration(days: 7));
      } else {
        _ret = d;
      }
    });
  }

  Future<void> _pickPassengers() async {
    var a = _adults, c = _children;
    await showModalBottomSheet(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, set) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ctx.t('flights.passengers'), style: WText.h2),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Text(ctx.t('flights.adults'), style: WText.body.copyWith(fontSize: 17))),
                QtyStepper(value: a, min: 1, max: 9 - c, onChanged: (v) => set(() => a = v)),
              ]),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: Text(ctx.t('flights.children'), style: WText.body.copyWith(fontSize: 17))),
                QtyStepper(value: c, min: 0, max: 9 - a, onChanged: (v) => set(() => c = v)),
              ]),
              const SizedBox(height: 20),
              PrimaryButton(ctx.t('common.done'), onPressed: () => Navigator.pop(ctx)),
            ]),
          ),
        ),
      ),
    );
    setState(() {
      _adults = a;
      _children = c;
    });
  }

  Future<void> _pickCabin() async {
    final v = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (final k in ['economy', 'premium', 'business'])
            ListTile(
              title: Text(ctx.t('flights.cabin.$k'), style: WText.body.copyWith(fontSize: 17)),
              trailing: k == _cabin ? const Icon(Icons.check) : null,
              onTap: () => Navigator.pop(ctx, k),
            ),
        ]),
      ),
    );
    if (v != null) setState(() => _cabin = v);
  }

  @override
  Widget build(BuildContext context) {
    final from = airportByCode(_from), to = airportByCode(_to);
    final paxText = [
      context.plural(_adults, 'adult'),
      if (_children > 0) context.plural(_children, 'child'),
    ].join(', ');

    return Scaffold(
      appBar: WAppBar(context.t('flights.title'), trailing: Icons.flight),
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: WColors.deepBlue, borderRadius: BorderRadius.circular(26)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${context.t('flights.title').toUpperCase()} / 2027', style: WText.caption.copyWith(color: WColors.sand, fontSize: 13)),
            const SizedBox(height: 6),
            Text(context.t('flights.find'), style: WText.h1.copyWith(color: WColors.white, fontSize: 30)),
            const SizedBox(height: 6),
            Text(context.t('flights.compare'), style: WText.body.copyWith(color: WColors.white, fontSize: 17)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          WChip(context.t('flights.round'), selected: _round, height: 52, onTap: () => setState(() => _round = true)),
          const SizedBox(width: 10),
          WChip(context.t('flights.oneway'), selected: !_round, height: 52, check: false, onTap: () => setState(() => _round = false)),
        ]),
        const SizedBox(height: 14),
        WCard(
          radius: 24,
          child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: SelectField(label: context.t('flights.from'), value: '${from.city.of(context)} (${from.code})', onTap: () => _pickAirport(true))),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: IconButton(
                  onPressed: () => setState(() {
                    final t = _from;
                    _from = _to;
                    _to = t;
                  }),
                  icon: const Icon(Icons.swap_horiz, color: WColors.coral),
                ),
              ),
              Expanded(child: SelectField(label: context.t('flights.to'), value: '${to.city.of(context)} (${to.code})', onTap: () => _pickAirport(false))),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: SelectField(label: context.t('flights.departure'), value: fmtDate(context, _dep), onTap: () => _pickDate(true))),
              const SizedBox(width: 12),
              Expanded(
                child: Opacity(
                  opacity: _round ? 1 : 0.4,
                  child: SelectField(label: context.t('flights.return'), value: _round ? fmtDate(context, _ret) : '—', done: _round, onTap: _round ? () => _pickDate(false) : null),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: SelectField(label: context.t('flights.passengers'), value: paxText, onTap: _pickPassengers)),
              const SizedBox(width: 12),
              Expanded(child: SelectField(label: context.t('flights.class'), value: context.t('flights.cabin.$_cabin'), onTap: _pickCabin)),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        PrimaryButton(context.t('flights.search'), onPressed: () {
          push(context, FlightResultsScreen(query: FlightQuery(_round, _from, _to, _dep, _ret, _adults, _children, _cabin)));
        }),
        const SizedBox(height: 10),
        Text(context.t('demo.priceNote'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
class FlightResultsScreen extends StatefulWidget {
  final FlightQuery query;
  const FlightResultsScreen({super.key, required this.query});
  @override
  State<FlightResultsScreen> createState() => _FlightResultsScreenState();
}

class _FlightResultsScreenState extends State<FlightResultsScreen> {
  int _sort = 0; // best, cheapest, fastest

  @override
  Widget build(BuildContext context) {
    final q = widget.query;
    final s = context.watch<AppState>();
    final from = airportByCode(q.from), to = airportByCode(q.to);
    final list = [...kFlights];
    if (_sort == 1) list.sort((a, b) => a.price.compareTo(b.price));
    if (_sort == 2) list.sort((a, b) => a.minutes.compareTo(b.minutes));

    return Scaffold(
      appBar: WAppBar(context.t('flights.results'), trailing: Icons.flight),
      bottomNavigationBar: const WayfaBottomNav(current: 1),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: WColors.deepBlue, borderRadius: BorderRadius.circular(26)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${context.t(q.roundTrip ? 'flights.round' : 'flights.oneway').toUpperCase()} · ${context.plural(q.pax, 'adult')}',
                style: WText.caption.copyWith(color: WColors.sand, fontSize: 13)),
            const SizedBox(height: 6),
            Text(context.tp('flights.toTitle', {'a': from.city.of(context), 'b': to.city.of(context)}), style: WText.h1.copyWith(color: WColors.white, fontSize: 30)),
            const SizedBox(height: 4),
            Text('${q.roundTrip ? fmtRange(context, q.depart, q.ret) : fmtDate(context, q.depart)} · ${context.t('flights.cabin.${q.cabin}')}',
                style: WText.body.copyWith(color: WColors.white, fontSize: 17)),
          ]),
        ),
        const SizedBox(height: 14),
        ChipRow(
          padding: EdgeInsets.zero,
          labels: [context.t('flights.best'), context.t('flights.cheapest'), context.t('flights.fastest')],
          selected: _sort,
          onSelect: (i) => setState(() => _sort = i),
        ),
        const SizedBox(height: 16),
        Text(context.tp('flights.matching', {'n': list.length}), style: WText.h2),
        const SizedBox(height: 12),
        for (final f in list)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: WCard(
              radius: 22,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              onTap: () => push(context, FlightDetailScreen(flight: f, query: q)),
              child: Column(children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(color: WColors.deepBlue, borderRadius: BorderRadius.circular(10)),
                    child: Text(f.code, style: WText.label.copyWith(color: WColors.white, fontSize: 14)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(f.airline, style: WText.h3.copyWith(fontSize: 19))),
                  Text(s.money(_fare(f, q) * q.pax), style: WText.price),
                ]),
                const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1, color: WColors.softGray)),
                Row(children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(f.depart, style: WText.h2),
                    Text(q.from, style: WText.label),
                  ]),
                  Expanded(
                    child: Column(children: [
                      Text(f.duration, style: WText.label.copyWith(fontWeight: FontWeight.w400)),
                      Text(context.plural(f.stops, 'stop'), style: WText.label.copyWith(fontWeight: FontWeight.w400)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('${f.arrive}${f.arriveNote.isEmpty ? '' : ' ${f.arriveNote}'}', style: WText.h2),
                    Text(q.to, style: WText.label),
                  ]),
                ]),
              ]),
            ),
          ),
        Text(context.t('demo.priceNote'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
class FlightDetailScreen extends StatelessWidget {
  final Flight flight;
  final FlightQuery query;
  const FlightDetailScreen({super.key, required this.flight, required this.query});

  @override
  Widget build(BuildContext context) {
    final f = flight, q = query;
    final s = context.watch<AppState>();
    final from = airportByCode(q.from), to = airportByCode(q.to);
    final total = _fare(f, q) * q.pax;

    Widget seg(String time, String place, String sub) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 64,
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(10)),
              child: Text(time, textAlign: TextAlign.center, style: WText.label.copyWith(fontSize: 15)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(place, style: WText.body.copyWith(fontSize: 17)),
                Text(sub, style: WText.label.copyWith(fontWeight: FontWeight.w400)),
              ]),
            ),
          ]),
        );

    final cd = f.connectionMin;
    return Scaffold(
      appBar: WAppBar(context.t('flights.detail'), trailing: Icons.flight),
      bottomNavigationBar: PriceCtaBar(
        price: s.money(total, code: true),
        caption: context.t(q.roundTrip ? 'flights.round' : 'flights.oneway'),
        action: context.t('flights.select'),
        onPressed: () {
          final dep = q.depart;
          final ret = q.roundTrip ? q.ret : q.depart;
          s.startDraft(BookingDraft(
            kind: const LText('FLIGHT', 'АВИАБИЛЕТ', 'ӘУЕ БИЛЕТІ'),
            title: LText('${from.city.en} → ${to.city.en}', '${from.city.ru} → ${to.city.ru}', '${from.city.kk} → ${to.city.kk}'),
            destination: to.city,
            image: destinationImageFor(q.to),
            start: dep,
            end: ret,
            base: _fare(f, q),
            taxes: 0,
            hasFlight: true,
            hasHotel: false,
          )..travelers = q.pax);
          push(context, const CheckoutScreen());
        },
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
        WCard(
          radius: 28,
          shadow: true,
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.circular(22)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                TagPill(context.t('flights.tag'), background: WColors.white),
                const SizedBox(height: 12),
                Row(children: [
                  Text(q.from, style: WText.h1.copyWith(fontSize: 32)),
                  const Spacer(),
                  const Icon(Icons.arrow_right_alt, size: 36),
                  const Spacer(),
                  Text(q.to, style: WText.h1.copyWith(fontSize: 32)),
                ]),
                const SizedBox(height: 6),
                Text('${context.plural(f.stops, 'stop')} · ${f.duration}', style: WText.label.copyWith(fontSize: 15)),
              ]),
            ),
            const SizedBox(height: 14),
            Overline(context.t(q.roundTrip ? 'flights.round' : 'flights.oneway')),
            const SizedBox(height: 4),
            Text(context.tp('flights.toTitle', {'a': from.city.of(context), 'b': to.city.of(context)}), style: WText.h1.copyWith(fontSize: 26)),
            Text('${q.roundTrip ? fmtRange(context, q.depart, q.ret) : fmtDate(context, q.depart)} · ${context.t('flights.cabin.${q.cabin}')}', style: WText.body.copyWith(fontSize: 16)),
            const Divider(height: 28, color: WColors.softGray),
            Row(children: [
              Expanded(child: Text(context.t(q.roundTrip ? 'flights.round' : 'flights.oneway'), style: WText.label)),
              Text(s.money(total, code: true), style: WText.price),
            ]),
          ]),
        ),
        const SizedBox(height: 14),
        WCard(
          radius: 24,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${context.t('flights.outbound')} · ${fmtDate(context, q.depart)}', style: WText.h2),
            const SizedBox(height: 14),
            seg(f.depart, '${from.city.of(context)} (${q.from})', '${f.airline} · ${f.flightNo1}'),
            seg(f.viaArrive, '${f.via.city.of(context)} (${f.via.code})', context.tp('flights.connection', {'t': '${cd ~/ 60}h ${cd % 60}m'})),
            seg(f.arrive, '${to.city.of(context)} (${q.to})', '${f.airline} · ${f.flightNo2}'),
          ]),
        ),
        const SizedBox(height: 12),
        WCard(
          radius: 20,
          child: Row(children: [
            const Icon(Icons.luggage_outlined),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.t('flights.baggage'), style: WText.h3),
                Text(context.t('flights.baggageSub'), style: WText.label.copyWith(fontWeight: FontWeight.w400)),
              ]),
            ),
          ]),
        ),
        if (q.roundTrip) ...[
          const SizedBox(height: 12),
          WCard(
            radius: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${context.t('flights.returnTitle')} · ${fmtDate(context, q.ret)}', style: WText.h2),
              const SizedBox(height: 8),
              Text('12:40 ${q.to} → 19:15 ${q.from} · ${context.plural(1, 'stop')} · ${f.via.city.of(context)}', style: WText.body.copyWith(fontSize: 16)),
            ]),
          ),
        ],
        const SizedBox(height: 12),
        Text(context.t('demo.priceNote'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

String destinationImageFor(String code) {
  switch (code) {
    case 'NRT':
      return img.tokyo;
    case 'CDG':
      return img.paris;
    case 'DXB':
      return img.dubai;
    case 'MLE':
      return img.maldives;
    case 'ZRH':
      return img.swiss;
    default:
      return img.santorini;
  }
}

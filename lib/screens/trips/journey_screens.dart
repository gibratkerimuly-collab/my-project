import 'dart:math' as math;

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

List<ItineraryDay> _itineraryFor(Booking b) {
  if (b.tourId != null) return tourById(b.tourId!).itinerary;
  final dest = b.title.en.toLowerCase().contains('paris') ? 'paris' : 'santorini';
  return planDaysFor(dest, b.end.difference(b.start).inDays + 1);
}

/// My Journey: departure countdown, digital itinerary, tickets, documents.
class JourneyScreen extends StatelessWidget {
  final Booking booking;
  const JourneyScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final s = context.watch<AppState>();
    final days = _itineraryFor(b);
    final left = DateTime(b.start.year, b.start.month, b.start.day).difference(DateTime.now()).inDays;
    final done = b.status == BookingStatus.completed;

    Widget group(List<Widget> rows) => WCard(
          padding: EdgeInsets.zero,
          radius: 22,
          child: Column(children: rows),
        );

    return Scaffold(
      appBar: WAppBar(context.t('journey.title')),
      bottomNavigationBar: const WayfaBottomNav(current: 2),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 16, 20, 24), children: [
        Text('${context.t('journey.booking')} ${b.ref}', style: WText.label.copyWith(color: WColors.muted, fontSize: 14)),
        const SizedBox(height: 10),
        WCard(
          radius: 26,
          padding: const EdgeInsets.all(12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Photo(b.image, height: 170, width: double.infinity, radius: 18),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.title.of(context), style: WText.h1.copyWith(fontSize: 26)),
                Text('${fmtRange(context, b.start, b.end)} · ${context.plural(b.travelers, 'traveler')}', style: WText.body.copyWith(color: WColors.muted)),
              ]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              decoration: BoxDecoration(color: WColors.deepBlue, borderRadius: BorderRadius.circular(16)),
              child: Row(children: [
                Expanded(child: Text(upper(context.t(done ? 'trips.completed' : 'journey.departsIn')), style: WText.caption.copyWith(color: WColors.white, fontSize: 14))),
                if (!done) Text(left < 0 ? context.t('journey.now') : context.plural(left, 'day'), style: WText.h2.copyWith(color: WColors.white)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: 22),
        Text(context.t('journey.digital'), style: WText.h1.copyWith(fontSize: 26)),
        const SizedBox(height: 10),
        WCard(
          padding: const EdgeInsets.only(bottom: 12),
          radius: 22,
          child: Column(children: [
            for (var i = 0; i < math.min(2, days.length); i++)
              ListRow(
                icon: Icons.calendar_today_outlined,
                title: '${context.t('common.dayWord')} ${i + 1} · ${days[i].title.of(context)}',
                subtitle: '${fmtDayMonth(context, b.start.add(Duration(days: i)))} · ${days[i].detail.of(context)}',
                divider: i > 0,
                onTap: () => push(context, FullItineraryScreen(booking: b)),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: OutlinePillButton(context.t('journey.fullItinerary'), onPressed: () => push(context, FullItineraryScreen(booking: b))),
            ),
          ]),
        ),
        const SizedBox(height: 22),
        Text(context.t('journey.tickets'), style: WText.h1.copyWith(fontSize: 26)),
        const SizedBox(height: 10),
        group([
          if (b.hasFlight)
            ListRow(
              icon: Icons.flight_outlined,
              title: context.t('journey.flightTickets'),
              subtitle: '${context.t('journey.roundTrip')} · ${b.ref}',
              onTap: () => push(context, TicketScreen(booking: b, hotel: false)),
            ),
          if (b.hasHotel)
            ListRow(
              icon: Icons.bed_outlined,
              title: context.t('journey.hotelVouchers'),
              subtitle: context.plural(2, 'stay'),
              divider: b.hasFlight,
              onTap: () => push(context, TicketScreen(booking: b, hotel: true)),
            ),
          if (!b.hasFlight && !b.hasHotel)
            ListRow(icon: Icons.confirmation_number_outlined, title: context.t('journey.boarding'), subtitle: b.ref, onTap: () => push(context, TicketScreen(booking: b, hotel: false))),
        ]),
        const SizedBox(height: 22),
        Text(context.t('journey.wallet'), style: WText.h1.copyWith(fontSize: 26)),
        const SizedBox(height: 10),
        group([
          for (final (i, k) in ['passport', 'visa', 'insurance'].indexed)
            ListRow(
              icon: [Icons.badge_outlined, Icons.description_outlined, Icons.shield_outlined][i],
              title: context.t('journey.$k'),
              subtitle: context.t((s.documents[k] ?? false) ? 'journey.saved' : 'journey.missing'),
              divider: i > 0,
              trailing: Switch(value: s.documents[k] ?? false, onChanged: (_) => s.toggleDocument(k)),
            ),
        ]),
      ]),
    );
  }
}

class FullItineraryScreen extends StatelessWidget {
  final Booking booking;
  const FullItineraryScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final days = _itineraryFor(booking);
    return Scaffold(
      appBar: WAppBar(context.t('journey.fullItinerary')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Text(booking.title.of(context), style: WText.h1),
        Text('${fmtRange(context, booking.start, booking.end)} · ${booking.ref}', style: WText.body.copyWith(color: WColors.muted)),
        const SizedBox(height: 16),
        for (var i = 0; i < days.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DayCard(
              day: i + 1,
              title: days[i].title.of(context),
              detail: '${fmtDayMonth(context, booking.start.add(Duration(days: i)))} · ${days[i].detail.of(context)}',
            ),
          ),
      ]),
    );
  }
}

/// Demo ticket / voucher with a generated barcode-style graphic.
class TicketScreen extends StatelessWidget {
  final Booking booking;
  final bool hotel;
  const TicketScreen({super.key, required this.booking, required this.hotel});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Scaffold(
      appBar: WAppBar(context.t(hotel ? 'journey.hotelVouchers' : 'journey.flightTickets')),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        WCard(
          radius: 26,
          shadow: true,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            TagPill(context.t(hotel ? 'journey.voucher' : 'journey.ticket'), background: WColors.sand),
            const SizedBox(height: 14),
            Text(b.title.of(context), style: WText.h1.copyWith(fontSize: 26)),
            const SizedBox(height: 6),
            Text(fmtRange(context, b.start, b.end), style: WText.body),
            const SizedBox(height: 4),
            Text('${context.plural(b.travelers, 'traveler')} · ${context.t('journey.booking')} ${b.ref}', style: WText.label),
            const SizedBox(height: 20),
            Container(
              height: 96,
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.circular(14)),
              child: CustomPaint(painter: _BarcodePainter(b.ref)),
            ),
            const SizedBox(height: 10),
            Center(child: Text(b.ref, style: WText.label.copyWith(letterSpacing: 2))),
          ]),
        ),
        const SizedBox(height: 14),
        Text(context.t('journey.demoTicket'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
      ]),
    );
  }
}

class _BarcodePainter extends CustomPainter {
  final String seed;
  _BarcodePainter(this.seed);
  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed.codeUnits.fold<int>(7, (a, b) => a * 31 + b));
    final paint = Paint()..color = WColors.deepBlue;
    var x = 0.0;
    while (x < size.width) {
      final w = 1.0 + rnd.nextInt(4);
      if (rnd.nextBool()) canvas.drawRect(Rect.fromLTWH(x, 0, w, size.height), paint);
      x += w + 1;
    }
  }

  @override
  bool shouldRepaint(covariant _BarcodePainter old) => old.seed != seed;
}

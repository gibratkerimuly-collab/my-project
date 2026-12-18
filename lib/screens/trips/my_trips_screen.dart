import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';
import 'journey_screens.dart';

class MyTripsScreen extends StatefulWidget {
  const MyTripsScreen({super.key});
  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> {
  bool _past = false;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final list = s.bookings.where((b) => (b.status == BookingStatus.completed) == _past).toList();
    final top = MediaQuery.paddingOf(context).top;

    return Column(children: [
      Container(
        color: WColors.white,
        padding: EdgeInsets.fromLTRB(20, top + 16, 20, 14),
        width: double.infinity,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.t('trips.title'), style: WText.h1.copyWith(fontSize: 34)),
          Text(context.t('trips.sub'), style: WText.body.copyWith(color: WColors.muted)),
        ]),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
          Row(children: [
            WChip(context.t('trips.upcoming'), selected: !_past, height: 52, onTap: () => setState(() => _past = false)),
            const SizedBox(width: 10),
            WChip(context.t('trips.past'), selected: _past, height: 52, onTap: () => setState(() => _past = true)),
          ]),
          const SizedBox(height: 16),
          if (list.isEmpty) EmptyState(icon: Icons.luggage_outlined, title: context.t('trips.empty'), body: context.t('trips.emptyBody')),
          for (final b in list)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: WCard(
                padding: const EdgeInsets.all(12),
                radius: 26,
                onTap: () => push(context, JourneyScreen(booking: b)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Photo(b.image, height: 190, width: double.infinity, radius: 18),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Row(children: [
                        Expanded(child: Text(b.title.of(context), style: WText.h2.copyWith(fontSize: 22))),
                        _StatusPill(b.status),
                      ]),
                      const SizedBox(height: 8),
                      Text('${fmtRange(context, b.start, b.end)} · ${context.plural(b.travelers, 'traveler')}', style: WText.body.copyWith(color: WColors.muted)),
                      const SizedBox(height: 6),
                      Row(children: [
                        Expanded(child: Text(b.ref, style: WText.body.copyWith(color: WColors.muted))),
                        Text(
                          context.t(b.status == BookingStatus.confirmed ? 'trips.viewJourney' : (b.status == BookingStatus.pending ? 'trips.viewBooking' : 'trips.viewTrip')),
                          style: WText.label.copyWith(fontSize: 16),
                        ),
                        const Icon(Icons.chevron_right, size: 22),
                      ]),
                    ]),
                  ),
                ]),
              ),
            ),
        ]),
      ),
    ]);
  }
}

class _StatusPill extends StatelessWidget {
  final BookingStatus status;
  const _StatusPill(this.status);
  @override
  Widget build(BuildContext context) {
    final (bg, fg, key) = switch (status) {
      BookingStatus.confirmed => (WColors.softGray, WColors.deepBlue, 'trips.confirmed'),
      BookingStatus.pending => (WColors.sand, WColors.deepBlue, 'trips.pending'),
      BookingStatus.completed => (WColors.deepBlue, WColors.white, 'trips.completed'),
    };
    return TagPill(context.t(key), background: bg, color: fg, fontSize: 15, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10));
  }
}

import 'package:flutter/material.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../models/models.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';
import '../trips/journey_screens.dart';
import 'package:provider/provider.dart';

class ConfirmationScreen extends StatelessWidget {
  final Booking booking;
  const ConfirmationScreen({super.key, required this.booking});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    final b = booking;
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: WAppBar(context.t('confirm.title'), showBack: false, trailing: Icons.lock_outline),
        bottomNavigationBar: BottomBar(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            PrimaryButton(context.t('confirm.viewJourney'), onPressed: () {
              Navigator.of(context).popUntil(ModalRoute.withName(Routes.main));
              s.goTab(2);
              push(context, JourneyScreen(booking: b));
            }),
            const SizedBox(height: 10),
            OutlinePillButton(context.t('confirm.backExplore'), onPressed: () {
              s.goTab(1);
              Navigator.of(context).popUntil(ModalRoute.withName(Routes.main));
            }),
          ]),
        ),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 20, 20, 24), children: [
          WCard(
            radius: 26,
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
            child: Column(children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 500),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Container(
                  width: 92,
                  height: 92,
                  decoration: const BoxDecoration(color: WColors.coral, shape: BoxShape.circle),
                  child: const Icon(Icons.check, color: WColors.white, size: 44),
                ),
              ),
              const SizedBox(height: 18),
              Text(context.tp('confirm.going', {'d': b.destination.of(context)}), textAlign: TextAlign.center, style: WText.h1.copyWith(fontSize: 30)),
              const SizedBox(height: 8),
              Text(context.t('confirm.sub'), textAlign: TextAlign.center, style: WText.body.copyWith(fontSize: 17)),
            ]),
          ),
          const SizedBox(height: 14),
          WCard(
            radius: 28,
            shadow: true,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.all(20),
                width: double.infinity,
                decoration: BoxDecoration(color: WColors.sand, borderRadius: BorderRadius.circular(22)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  TagPill(context.t('confirm.tag'), background: WColors.white),
                  const SizedBox(height: 14),
                  Text(b.title.of(context), style: WText.h1.copyWith(fontSize: 26)),
                  const SizedBox(height: 10),
                  Text(context.t('confirm.itineraryReady'), style: WText.label.copyWith(fontSize: 15, fontWeight: FontWeight.w400)),
                ]),
              ),
              const SizedBox(height: 14),
              Overline(context.t('trips.confirmed')),
              const SizedBox(height: 4),
              Text(b.title.of(context), style: WText.h1.copyWith(fontSize: 26)),
              Text('${fmtRange(context, b.start, b.end)} · ${context.plural(b.travelers, 'traveler')}', style: WText.body.copyWith(fontSize: 16)),
              const Divider(height: 26, color: WColors.softGray),
              Row(children: [
                Expanded(child: Text(context.t('confirm.reference'), style: WText.label)),
                Text(b.ref, style: WText.h2),
              ]),
            ]),
          ),
          const SizedBox(height: 12),
          WCard(
            radius: 18,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Row(children: [
              Expanded(child: Text(context.t('confirm.paid'), style: WText.body.copyWith(fontSize: 17))),
              Text(s.money(b.total, code: true), style: WText.body.copyWith(fontSize: 17)),
            ]),
          ),
          const SizedBox(height: 12),
          Text(context.t('confirm.demo'), style: WText.label.copyWith(color: WColors.muted, fontWeight: FontWeight.w400)),
        ]),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/colors.dart';
import '../../data/demo_data.dart';
import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';

/// Three onboarding screens (Figma 02 · Onboarding).
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _page = 0;

  void _finish() {
    context.read<AppState>().completeOnboarding();
    Navigator.of(context).pushReplacementNamed(Routes.login);
  }

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    final pages = [
      _Page(
        visual: Image.asset(img.onbMaldives, fit: BoxFit.cover),
        overline: context.t('onb.1.over'),
        title: context.t('onb.1.title'),
        body: context.t('onb.1.body'),
      ),
      _Page(
        visual: Row(children: [
          Expanded(child: _Half(image: img.onbGroup, label: context.t('onb.2.group'))),
          const SizedBox(width: 4),
          Expanded(child: _Half(image: img.onbSolo, label: context.t('onb.2.solo'))),
        ]),
        overline: context.t('onb.2.over'),
        title: context.t('onb.2.title'),
        body: context.t('onb.2.body'),
      ),
      _Page(
        visual: Stack(fit: StackFit.expand, children: [
          Image.asset(img.paris, fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 44),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              _FloatCard(icon: Icons.near_me_outlined, title: context.t('onb.3.flight'), sub: context.t('onb.3.flightSub')),
              const SizedBox(height: 10),
              _FloatCard(icon: Icons.bed_outlined, title: context.t('onb.3.hotel'), sub: context.t('onb.3.hotelSub')),
              const SizedBox(height: 10),
              _FloatCard(icon: Icons.map_outlined, title: context.t('onb.3.map'), sub: context.t('onb.3.mapSub')),
            ]),
          ),
        ]),
        overline: context.t('onb.3.over'),
        title: context.t('onb.3.title'),
        body: context.t('onb.3.body'),
      ),
    ];

    return Scaffold(
      body: Column(children: [
        Expanded(
          child: PageView.builder(
            controller: _pc,
            itemCount: pages.length,
            onPageChanged: (i) => setState(() => _page = i),
            itemBuilder: (_, i) {
              final p = pages[i];
              return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(
                  height: h * 0.58,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(48)),
                    child: p.visual,
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Overline(p.overline),
                      const SizedBox(height: 10),
                      Text(p.title, style: WText.h1.copyWith(fontSize: 32, height: 1.12)),
                      const SizedBox(height: 10),
                      Text(p.body, style: WText.body.copyWith(fontSize: 16)),
                    ]),
                  ),
                ),
              ]);
            },
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(children: [
              Row(children: [
                for (var i = 0; i < pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.only(right: 6),
                    width: i == _page ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                        color: i == _page ? WColors.coral : WColors.sand, borderRadius: BorderRadius.circular(4)),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: _finish,
                  child: Text(context.t('onb.skip'), style: WText.body.copyWith(fontSize: 17)),
                ),
              ]),
              const SizedBox(height: 12),
              PrimaryButton(
                _page == pages.length - 1 ? context.t('onb.start') : context.t('onb.next'),
                onPressed: () {
                  if (_page == pages.length - 1) {
                    _finish();
                  } else {
                    _pc.nextPage(duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
                  }
                },
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

class _Page {
  final Widget visual;
  final String overline, title, body;
  _Page({required this.visual, required this.overline, required this.title, required this.body});
}

class _Half extends StatelessWidget {
  final String image;
  final String label;
  const _Half({required this.image, required this.label});
  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        Image.asset(image, fit: BoxFit.cover),
        Positioned(
          left: 14,
          right: 14,
          bottom: 48,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(999)),
            child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label.copyWith(fontSize: 15)),
          ),
        ),
      ]);
}

class _FloatCard extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  const _FloatCard({required this.icon, required this.title, required this.sub});
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: WColors.white, borderRadius: BorderRadius.circular(22)),
        child: Row(children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: WColors.ivory, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, size: 20, color: WColors.deepBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: WText.h3.copyWith(fontSize: 18)),
              Text(sub, maxLines: 1, overflow: TextOverflow.ellipsis, style: WText.label),
            ]),
          ),
        ]),
      );
}

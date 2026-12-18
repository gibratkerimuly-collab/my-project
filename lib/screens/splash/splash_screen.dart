import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routing/routes.dart';
import '../../core/theme/colors.dart';
import '../../data/demo_data.dart';
import '../../providers/app_state.dart';

/// Splash — Santorini photo fading into Warm Ivory, original logo, and the
/// coral flight line with a paper plane.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1800))..forward();

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2400), () {
      if (!mounted) return;
      final s = context.read<AppState>();
      final next = !s.onboarded ? Routes.onboarding : (s.loggedIn ? Routes.main : Routes.login);
      Navigator.of(context).pushReplacementNamed(next);
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: WColors.ivory,
      body: Stack(fit: StackFit.expand, children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: h * 0.68,
          child: Image.asset(img.splash, fit: BoxFit.cover, alignment: Alignment.bottomCenter),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: h * 0.32,
          height: h * 0.3,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [WColors.ivory, Color(0xCCF6F2EC), Color(0x00F6F2EC)],
              ),
            ),
          ),
        ),
        Positioned(
          top: h * 0.2,
          left: 0,
          right: 0,
          child: FadeTransition(
            opacity: CurvedAnimation(parent: _c, curve: const Interval(0, 0.5)),
            child: Center(child: Image.asset(img.logo, width: 210)),
          ),
        ),
        Positioned(
          top: h * 0.5,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedBuilder(
              animation: _c,
              builder: (_, __) {
                final t = Curves.easeOut.transform(((_c.value - 0.3) / 0.7).clamp(0.0, 1.0).toDouble());
                return Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 120 * t, height: 2, color: WColors.coral),
                  const SizedBox(width: 10),
                  Opacity(opacity: t, child: const Icon(Icons.near_me_outlined, color: WColors.coral, size: 26)),
                ]);
              },
            ),
          ),
        ),
      ]),
    );
  }
}

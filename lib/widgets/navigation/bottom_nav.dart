import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/localization/l10n.dart';
import '../../core/routing/routes.dart';
import '../../core/theme/colors.dart';
import '../../providers/app_state.dart';

/// Five-tab bottom navigation (Figma: Navigation & languages).
/// When used on a pushed screen it returns to the main shell on tap.
class WayfaBottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int>? onTap;
  const WayfaBottomNav({super.key, required this.current, this.onTap});

  static const _icons = [
    Icons.home_outlined,
    Icons.explore_outlined,
    Icons.work_outline,
    Icons.favorite_border,
    Icons.person_outline,
  ];
  static const _keys = ['nav.home', 'nav.explore', 'nav.bookings', 'nav.favorites', 'nav.profile'];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: WColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        boxShadow: [BoxShadow(color: WColors.shadow, blurRadius: 20, offset: Offset(0, -4))],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 68,
          child: Row(children: [
            for (var i = 0; i < 5; i++)
              Expanded(
                child: InkResponse(
                  onTap: () {
                    if (onTap != null) {
                      onTap!(i);
                    } else {
                      context.read<AppState>().goTab(i);
                      Navigator.of(context).popUntil(ModalRoute.withName(Routes.main));
                    }
                  },
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(_icons[i], size: 26, color: i == current ? WColors.coral : WColors.muted),
                    const SizedBox(height: 4),
                    Text(
                      context.t(_keys[i]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: i == current ? WColors.coral : WColors.muted,
                      ),
                    ),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_state.dart';
import '../../widgets/widgets.dart';
import '../explore/explore_screen.dart';
import '../favorites/favorites_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';
import '../trips/my_trips_screen.dart';

/// Hosts the five bottom-navigation tabs.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final tab = context.select<AppState, int>((s) => s.tab);
    return Scaffold(
      body: IndexedStack(index: tab, children: const [
        HomeScreen(),
        ExploreScreen(),
        MyTripsScreen(),
        FavoritesScreen(),
        ProfileScreen(),
      ]),
      bottomNavigationBar: WayfaBottomNav(current: tab, onTap: (i) => context.read<AppState>().goTab(i)),
    );
  }
}

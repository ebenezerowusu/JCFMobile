import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:jcf_ui/jcf_ui.dart';

import '../features/player/mini_player.dart';
import '../l10n/app_localizations.dart';

/// Bottom-nav shell (designs 19-31): Home · Learn · Practice · Programs ·
/// More. Give and Profile live under More (Quick Actions, design 29).
class HomeShell extends StatelessWidget {
  const HomeShell({super.key, required this.navigationShell});
  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    return Scaffold(
      body: navigationShell,
      // The mini player docks above the tab bar on every tab while
      // something is loaded (design "Mini player"); it is nothing otherwise.
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const MiniPlayer(),
          // Design Foundations tab bar (canvas "TabBar" board).
          JcfTabBar(
            currentIndex: navigationShell.currentIndex,
            onSelected: (i) => navigationShell.goBranch(
              i,
              // Tapping the current tab returns to its first screen.
              initialLocation: i == navigationShell.currentIndex,
            ),
            items: [
              JcfTabItem(
                icon: Icons.home_outlined,
                selectedIcon: Icons.home_rounded,
                label: t.tabHome,
              ),
              JcfTabItem(
                icon: Icons.menu_book_outlined,
                selectedIcon: Icons.menu_book_rounded,
                label: t.tabLearn,
              ),
              JcfTabItem(
                icon: Icons.spa_outlined,
                selectedIcon: Icons.spa_rounded,
                label: t.tabPractice,
              ),
              JcfTabItem(
                icon: Icons.layers_outlined,
                selectedIcon: Icons.layers_rounded,
                label: t.tabPrograms,
              ),
              JcfTabItem(icon: Icons.menu_rounded, label: t.tabMore),
            ],
          ),
        ],
      ),
    );
  }
}

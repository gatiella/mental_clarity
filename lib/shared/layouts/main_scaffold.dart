import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_router.dart';

class MainScaffold extends StatelessWidget {
  final Widget child;
  const MainScaffold({super.key, required this.child});

  static const _destinations = [
    _Dest(route: AppRoutes.dashboard, icon: Icons.grid_view_rounded,      selectedIcon: Icons.grid_view_rounded, label: 'Home'),
    _Dest(route: AppRoutes.sleep,     icon: Icons.bedtime_outlined,        selectedIcon: Icons.bedtime_rounded,     label: 'Sleep'),
    _Dest(route: AppRoutes.stress,    icon: Icons.favorite_outline,        selectedIcon: Icons.favorite_rounded,    label: 'Stress'),
    _Dest(route: AppRoutes.focus,     icon: Icons.timer_outlined,          selectedIcon: Icons.timer_rounded,       label: 'Focus'),
    _Dest(route: AppRoutes.journal,   icon: Icons.auto_stories_outlined,   selectedIcon: Icons.auto_stories_rounded, label: 'Journal'),
  ];

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    int index = _destinations.indexWhere((d) => location.startsWith(d.route));
    if (index == -1) index = 0;

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) => context.go(_destinations[i].route),
        destinations: _destinations
            .map((d) => NavigationDestination(
                  icon: Icon(d.icon),
                  selectedIcon: Icon(d.selectedIcon),
                  label: d.label,
                ))
            .toList(),
      ),
    );
  }
}

class _Dest {
  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final String label;
  const _Dest({
    required this.route,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}

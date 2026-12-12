import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final tabs = [AppTab.home, AppTab.search, AppTab.saved, AppTab.profile];
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: AppBottomNavigation(
        current: tabs[navigationShell.currentIndex],
        onSelected: (tab) {
          final index = tabs.indexOf(tab);
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

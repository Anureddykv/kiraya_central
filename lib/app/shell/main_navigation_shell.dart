import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/shell/bottom_navigation_controller.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  DateTime? _lastPressed;

  @override
  Widget build(BuildContext context) {
    final navController =
        findOrPutController(() => BottomNavigationController());
    final tabs = BottomNavigationController.tabs;

    return PopScope(
      canPop: widget.navigationShell.currentIndex != 0,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastPressed == null ||
            now.difference(_lastPressed!) > const Duration(seconds: 2)) {
          _lastPressed = now;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Press back again to exit'),
              duration: Duration(seconds: 2),
            ),
          );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: widget.navigationShell,
        bottomNavigationBar: AppBottomNavigation(
          current: tabs[widget.navigationShell.currentIndex],
          onSelected: (tab) {
            final index = tabs.indexOf(tab);
            navController.setIndex(index);
            widget.navigationShell.goBranch(
              index,
              initialLocation: index == widget.navigationShell.currentIndex,
            );
          },
        ),
      ),
    );
  }
}

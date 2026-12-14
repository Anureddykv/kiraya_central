import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:kiraya_central/app/shell/bottom_navigation_controller.dart';
import 'package:kiraya_central/core/state/getx_controller_finder.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

class MainNavigationShell extends StatelessWidget {
  const MainNavigationShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final navController =
        findOrPutController(() => BottomNavigationController());
    final tabs = BottomNavigationController.tabs;
    return Scaffold(
      body: navigationShell,
      floatingActionButton: const PlatformPostFab(),
      bottomNavigationBar: AppBottomNavigation(
        current: tabs[navigationShell.currentIndex],
        onSelected: (tab) {
          final index = tabs.indexOf(tab);
          navController.setIndex(index);
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

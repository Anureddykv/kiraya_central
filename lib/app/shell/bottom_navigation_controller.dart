import 'package:get/get.dart';
import 'package:kiraya_central/shared/widgets/app_bottom_navigation.dart';

class BottomNavigationController extends GetxController {
  final currentTab = AppTab.home.obs;
  final currentIndex = 0.obs;

  static const tabs = [
    AppTab.home,
    AppTab.search,
    AppTab.saved,
    AppTab.profile,
  ];

  void setIndex(int index) {
    if (index < 0 || index >= tabs.length) return;
    currentIndex.value = index;
    currentTab.value = tabs[index];
  }

  void setTab(AppTab tab) {
    final index = tabs.indexOf(tab);
    if (index != -1) {
      currentIndex.value = index;
      currentTab.value = tab;
    }
  }
}

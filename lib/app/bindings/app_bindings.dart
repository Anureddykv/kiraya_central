import 'package:get/get.dart';
import 'package:kiraya_central/app/shell/bottom_navigation_controller.dart';
import 'package:kiraya_central/features/authentication/presentation/controllers/auth_controller.dart';
import 'package:kiraya_central/features/favorites/presentation/controllers/favorites_controller.dart';
import 'package:kiraya_central/features/home/presentation/controllers/home_controller.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';
import 'package:kiraya_central/features/property_details/presentation/controllers/property_details_controller.dart';
import 'package:kiraya_central/features/property_listing/presentation/controllers/property_listing_controller.dart';
import 'package:kiraya_central/features/search/presentation/controllers/property_search_controller.dart';
import 'package:kiraya_central/features/services/presentation/controllers/services_controller.dart';
import 'package:kiraya_central/features/splash/presentation/controllers/splash_controller.dart';

class AppBindings extends Bindings {
  @override
  void dependencies() {
    Get.put<BottomNavigationController>(
      BottomNavigationController(),
      permanent: true,
    );
    Get.put<AuthController>(AuthController(), permanent: true);
    Get.put<FavoritesController>(FavoritesController(), permanent: true);
    Get.put<ProfileController>(ProfileController(), permanent: true);

    Get.lazyPut<SplashController>(() => SplashController(), fenix: true);
    Get.lazyPut<HomeController>(() => HomeController(), fenix: true);
    Get.lazyPut<PropertySearchController>(
      () => PropertySearchController(),
      fenix: true,
    );
    Get.lazyPut<PropertyDetailsController>(
      () => PropertyDetailsController(),
      fenix: true,
    );
    Get.lazyPut<PropertyListingController>(
      () => PropertyListingController(),
      fenix: true,
    );
    Get.lazyPut<ServicesController>(() => ServicesController(), fenix: true);
  }
}

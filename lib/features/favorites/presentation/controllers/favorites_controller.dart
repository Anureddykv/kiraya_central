import 'package:get/get.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class FavoritesController extends GetxController {
  final savedIds = <String>{}.obs;
  final savedListings = <DemoListing>[].obs;

  int get savedCount => savedIds.length;

  bool isSaved(String id) => savedIds.contains(id);

  void toggleSaved(String id) {
    if (savedIds.contains(id)) {
      savedIds.remove(id);
    } else {
      savedIds.add(id);
    }
  }
}

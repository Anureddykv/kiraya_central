import 'package:get/get.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class FavoritesController extends GetxController {
  final savedIds = <String>{'1', '2', '3'}.obs;

  List<DemoListing> get savedListings =>
      demoListings.where((item) => savedIds.contains(item.id)).toList();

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

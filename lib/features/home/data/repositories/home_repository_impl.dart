import 'package:kiraya_central/shared/models/demo_listing.dart';

class HomeRepositoryImpl {
  HomeRepositoryImpl({dynamic apiClient});

  Future<List<DemoListing>> getProperties({bool isSale = false}) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return demoListings;
  }
}

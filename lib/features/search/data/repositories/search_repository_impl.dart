import 'package:kiraya_central/shared/models/demo_listing.dart';

class SearchRepositoryImpl {
  SearchRepositoryImpl({dynamic apiClient});

  Future<List<DemoListing>> searchProperties(Map<String, dynamic> params) async {
    await Future.delayed(const Duration(milliseconds: 200));
    return demoListings;
  }

  Future<List<String>> getPlaceSuggestions(String query, String session, {bool areas = false}) async {
    return ['Kondapur', 'Gachibowli', 'Hitech City', 'Madhapur', 'Banjara Hills'];
  }

  Future<List<String>> getMarketAreas(String city) async {
    return ['Kondapur', 'Gachibowli', 'Hitech City', 'Madhapur', 'Ameerpet'];
  }
}

import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class FavoritesRepositoryImpl {
  FavoritesRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  String get _url => '${AppConfig.instance.mobileApiUrl}/me/favourites';

  Future<List<DemoListing>> getFavorites() async {
    final res = await _api.get<Map<String, dynamic>>(_url);
    return [
      for (final j in res.data?['items'] as List? ?? const [])
        DemoListing.fromJson(j as Map<String, dynamic>),
    ];
  }

  Future<void> setSaved(DemoListing listing, {required bool saved}) async {
    final url = '$_url/${listing.type}/${listing.id}';
    saved ? await _api.put<dynamic>(url) : await _api.delete<dynamic>(url);
  }
}

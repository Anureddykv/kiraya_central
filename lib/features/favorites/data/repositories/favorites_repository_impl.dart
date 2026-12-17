import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class FavoritesRepositoryImpl {
  FavoritesRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<DemoListing>> getFavorites() async {
    final path = '${AppConfig.instance.baseUrl}/api/me/favourites';
    debugPrint('[FAV REPO] GET Favorites -> URL: $path');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);
      final data = response.data ?? {};
      final rawList = data['items'] as List<dynamic>? ?? [];
      return rawList
          .map((e) => DemoListing.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('[FAV REPO] Get favorites error: $e');
      return [];
    }
  }

  Future<void> toggleFavorite(String type, String id, bool save) async {
    final path = '${AppConfig.instance.baseUrl}/api/me/favourites/$type/$id';
    debugPrint('[FAV REPO] ${save ? "PUT" : "DELETE"} Favorite -> URL: $path');
    try {
      if (save) {
        await _apiClient.put<Map<String, dynamic>>(path);
      } else {
        await _apiClient.delete<Map<String, dynamic>>(path);
      }
    } catch (e) {
      debugPrint('[FAV REPO] Toggle favorite error: $e');
    }
  }
}

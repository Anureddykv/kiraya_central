import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/features/profile/presentation/controllers/profile_controller.dart';

class ProfileRepositoryImpl {
  ProfileRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<List<UserListingItem>> getMyListings() async {
    final path = '${AppConfig.instance.baseUrl}/api/me/listings';
    debugPrint('[PROFILE REPO] GET My Listings -> URL: $path');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);
      final data = response.data ?? {};
      final rawList = data['items'] as List<dynamic>? ?? [];
      return rawList.map((e) {
        final map = e as Map<String, dynamic>;
        return UserListingItem(
          title: map['title']?.toString() ?? 'Untitled Property',
          status: map['status']?.toString() == '1' ? 'Live' : 'Under review',
        );
      }).toList();
    } catch (e) {
      debugPrint('[PROFILE REPO] Get my listings error: $e');
      return [];
    }
  }

  Future<List<VisitRequestItem>> getVisitRequests() async {
    final path = '${AppConfig.instance.baseUrl}/api/me/visits';
    debugPrint('[PROFILE REPO] GET Visit Requests -> URL: $path');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);
      final data = response.data ?? {};
      final rawList = data['items'] as List<dynamic>? ?? [];
      return rawList.map((e) {
        final map = e as Map<String, dynamic>;
        return VisitRequestItem(
          title: map['propertyTitle']?.toString() ?? map['title']?.toString() ?? 'Property Visit',
          when: map['scheduledAt']?.toString() ?? map['when']?.toString() ?? 'Scheduled',
          status: map['status']?.toString() ?? 'Pending',
        );
      }).toList();
    } catch (e) {
      debugPrint('[PROFILE REPO] Get visit requests error: $e');
      return [];
    }
  }
}

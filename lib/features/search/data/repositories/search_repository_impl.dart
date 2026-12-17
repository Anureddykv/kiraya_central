import 'package:flutter/foundation.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class SearchResultData {
  const SearchResultData({
    required this.items,
    required this.total,
    required this.page,
    required this.totalPages,
  });

  final List<DemoListing> items;
  final int total;
  final int page;
  final int totalPages;
}

class SearchRepositoryImpl {
  SearchRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  final ApiClient _apiClient;

  Future<SearchResultData> searchProperties({
    int page = 1,
    int perPage = 10,
    String? type,
    String? near,
    String? sort,
    String? query,
    String? bhk,
    String? furnishing,
  }) async {
    final path = AppConfig.instance.listingsUrl;
    final params = <String, dynamic>{
      'page': page,
      'perPage': perPage,
      if (type != null && type.isNotEmpty) 'type': type,
      if (near != null && near.isNotEmpty) 'near': near,
      if (sort != null && sort.isNotEmpty) 'sort': sort,
      if (query != null && query.isNotEmpty) 'search': query,
      if (bhk != null && bhk.isNotEmpty) 'beds': bhk,
      if (furnishing != null && furnishing.isNotEmpty) 'furnishing': furnishing,
    };

    debugPrint('[SEARCH REPO] GET Listings -> URL: $path | Params: $params');
    final response = await _apiClient.get<Map<String, dynamic>>(
      path,
      queryParameters: params,
    );
    final data = response.data ?? {};
    final rawList = data['items'] as List<dynamic>? ?? [];
    final items = rawList
        .map((j) => DemoListing.fromJson(j as Map<String, dynamic>))
        .toList();
    final total = (data['total'] as num?)?.toInt() ?? items.length;
    final totalPages = (data['totalPages'] as num?)?.toInt() ?? 1;

    debugPrint('[SEARCH REPO] SUCCESS -> Page: $page/$totalPages | Total: $total | Items: ${items.length}');
    return SearchResultData(
      items: items,
      total: total,
      page: page,
      totalPages: totalPages,
    );
  }

  Future<DemoListing?> getPropertyDetails(String type, String id) async {
    final path = '${AppConfig.instance.baseUrl}/api/listings/$type/$id';
    debugPrint('[SEARCH REPO] GET Listing Details -> URL: $path');
    final response = await _apiClient.get<Map<String, dynamic>>(path);
    final data = response.data;
    if (data != null) {
      return DemoListing.fromJson(data);
    }
    return null;
  }

  Future<List<String>> getPlaceSuggestions(String query, String session, {bool areas = false}) async {
    final trimmed = query.trim();
    if (trimmed.length < 2 || trimmed.length > 120) {
      return [];
    }
    final path = '${AppConfig.instance.baseUrl}/api/places';
    final params = <String, dynamic>{
      'q': trimmed,
      'session': session,
      if (areas) 'areas': 1,
    };

    debugPrint('[SEARCH REPO] GET Places -> URL: $path | Params: $params');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        path,
        queryParameters: params,
      );
      final data = response.data ?? {};
      final rawList = data['items'] as List<dynamic>? ?? [];
      return rawList.map((item0) {
        if (item0 is Map) {
          final label = item0['label']?.toString() ?? '';
          final secondary = item0['secondary']?.toString() ?? '';
          return secondary.isNotEmpty ? '$label, $secondary' : label;
        }
        return item0.toString();
      }).where((s) => s.isNotEmpty).toList();
    } catch (e) {
      debugPrint('[SEARCH REPO] Places error (returning empty per spec): $e');
      return []; // Per API Guide: Provider errors return an empty result, never an error
    }
  }

  Future<List<String>> getMarketAreas(String city) async {
    final path = '${AppConfig.instance.baseUrl}/api/market-analysis/areas';
    final params = <String, dynamic>{
      'state': city.trim().toLowerCase(),
    };

    debugPrint('[SEARCH REPO] GET Market Areas -> URL: $path | Params: $params');
    try {
      final response = await _apiClient.get<List<dynamic>>(
        path,
        queryParameters: params,
      );
      final rawList = response.data ?? [];
      return rawList.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    } catch (e) {
      debugPrint('[SEARCH REPO] Market areas error: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> getOptions() async {
    final path = AppConfig.instance.optionsUrl;
    debugPrint('[SEARCH REPO] GET Options -> URL: $path');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);
      return response.data ?? {};
    } catch (e) {
      debugPrint('[SEARCH REPO] Options error: $e');
      return {};
    }
  }

  Future<List<dynamic>> getNearbyListings(String type, String id) async {
    final path = '${AppConfig.instance.baseUrl}/api/listings/$type/$id/nearby';
    debugPrint('[SEARCH REPO] GET Nearby -> URL: $path');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);
      final data = response.data ?? {};
      return data['items'] as List<dynamic>? ?? [];
    } catch (e) {
      debugPrint('[SEARCH REPO] Nearby error: $e');
      return [];
    }
  }
}

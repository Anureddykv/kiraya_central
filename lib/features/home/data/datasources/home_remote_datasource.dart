import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

abstract class HomeRemoteDataSource {
  Future<List<DemoListing>> getNewListings({
    String type = 'rent',
    int perPage = 10,
  });

  Future<List<DemoListing>> getNearYouListings({
    required String near,
    String type = 'rent',
    int perPage = 10,
  });
}

class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  final ApiClient _apiClient;

  @override
  Future<List<DemoListing>> getNewListings({
    String type = 'rent',
    int perPage = 10,
  }) async {
    final path = AppConfig.instance.listingsUrl;
    final params = {
      'type': type,
      'sort': 'newest',
      'page': 1,
      'perPage': perPage,
    };
    debugPrint('[HOME DATASOURCE] GET New Listings -> URL: $path | Params: $params');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        path,
        queryParameters: params,
      );
      debugPrint('[HOME DATASOURCE] New Listings SUCCESS -> Status: ${response.statusCode}');
      final data = response.data ?? {};
      final rawList = data['items'] as List<dynamic>? ?? [];
      return rawList.map((j) => DemoListing.fromJson(j as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('[HOME DATASOURCE] New Listings ERROR -> Status: ${e.response?.statusCode} | Data: ${e.response?.data}');
      rethrow;
    }
  }

  @override
  Future<List<DemoListing>> getNearYouListings({
    required String near,
    String type = 'rent',
    int perPage = 10,
  }) async {
    final path = AppConfig.instance.propertiesUrl;
    final params = {
      'near': near,
      'type': type,
      'perPage': perPage,
    };
    debugPrint('[HOME DATASOURCE] GET Near You Listings -> URL: $path | Params: $params');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        path,
        queryParameters: params,
      );
      debugPrint('[HOME DATASOURCE] Near You Listings SUCCESS -> Status: ${response.statusCode}');
      final data = response.data ?? {};
      final rawList = data['items'] as List<dynamic>? ?? [];
      return rawList.map((j) => DemoListing.fromJson(j as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      debugPrint('[HOME DATASOURCE] Near You ERROR -> Status: ${e.response?.statusCode} | Data: ${e.response?.data}');
      rethrow;
    }
  }
}

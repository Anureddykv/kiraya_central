import 'package:flutter/foundation.dart';
import 'package:kiraya_central/features/home/data/datasources/home_remote_datasource.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class HomeRepositoryImpl {
  HomeRepositoryImpl({HomeRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? HomeRemoteDataSourceImpl();

  final HomeRemoteDataSource _remoteDataSource;

  Future<List<DemoListing>> getNewListings({
    bool isSale = false,
    int perPage = 5,
  }) async {
    final type = isSale ? 'sell' : 'rent';
    try {
      debugPrint('[HOME REPO] Fetching New Listings ($type, perPage: $perPage)...');
      final result = await _remoteDataSource.getNewListings(type: type, perPage: perPage);
      if (result.isNotEmpty) return result;
    } catch (e) {
      debugPrint('[HOME REPO] New Listings remote call failed ($e). Using local fallback listings.');
    }
    return demoListings.where((item) => isSale ? item.isSale : !item.isSale).toList();
  }

  Future<List<DemoListing>> getNearYouListings({
    required String cityOrLocality,
    bool isSale = false,
    int perPage = 5,
  }) async {
    final type = isSale ? 'sell' : 'rent';
    try {
      debugPrint('[HOME REPO] Fetching Near You Listings ($cityOrLocality, $type, perPage: $perPage)...');
      final result = await _remoteDataSource.getNearYouListings(
        near: cityOrLocality,
        type: type,
        perPage: perPage,
      );
      if (result.isNotEmpty) return result;
    } catch (e) {
      debugPrint('[HOME REPO] Near You remote call failed ($e). Using local fallback listings.');
    }
    return demoListings.where((item) => isSale ? item.isSale : !item.isSale).toList();
  }
}

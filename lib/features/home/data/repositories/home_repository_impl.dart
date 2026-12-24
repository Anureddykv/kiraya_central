import 'package:kiraya_central/features/home/data/datasources/home_remote_datasource.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

class HomeRepositoryImpl {
  HomeRepositoryImpl({HomeRemoteDataSource? remoteDataSource})
      : _remoteDataSource = remoteDataSource ?? HomeRemoteDataSourceImpl();

  final HomeRemoteDataSource _remoteDataSource;

  Future<List<DemoListing>> getNewListings({
    required bool isSale,
    String? propertyType,
    int perPage = 5,
  }) =>
      _remoteDataSource.getListings(
        type: isSale ? 'sell' : 'rent',
        perPage: perPage,
        propertyType: propertyType,
        sort: 'newest',
      );

  Future<List<DemoListing>> getNearYouListings({
    required String cityOrLocality,
    required bool isSale,
    String? propertyType,
    int perPage = 5,
  }) =>
      _remoteDataSource.getListings(
        type: isSale ? 'sell' : 'rent',
        perPage: perPage,
        near: cityOrLocality,
        propertyType: propertyType,
        sort: 'newest',
      );
}

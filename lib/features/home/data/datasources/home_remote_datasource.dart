import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

abstract class HomeRemoteDataSource {
  Future<List<DemoListing>> getListings({
    required String type,
    required int perPage,
    String? near,
    String? propertyType,
    String? sort,
  });
}

/// The home rows are short searches, newest first.
class HomeRemoteDataSourceImpl implements HomeRemoteDataSource {
  HomeRemoteDataSourceImpl({SearchRepositoryImpl? search})
      : _search = search ?? SearchRepositoryImpl();

  final SearchRepositoryImpl _search;

  @override
  Future<List<DemoListing>> getListings({
    required String type,
    required int perPage,
    String? near,
    String? propertyType,
    String? sort,
  }) async {
    final res = await _search.searchProperties(
      type: type,
      perPage: perPage,
      near: near,
      propertyType: propertyType,
      sort: sort ?? 'newest',
    );
    return res.items;
  }
}

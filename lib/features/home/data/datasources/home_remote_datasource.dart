import 'package:kiraya_central/features/search/data/repositories/search_repository_impl.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

abstract class HomeRemoteDataSource {
  Future<List<DemoListing>> getListings({
    required String type,
    required int perPage,
    String? near,
    String? propertyType,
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
  }) async {
    final res = await _search.searchProperties(
      type: type,
      perPage: perPage,
      near: near,
      propertyType: propertyType,
    );
    // The server widens a search that finds nothing; here that would show an
    // apartment under "Villa", or another city under "Near you".
    return res.relaxed.isEmpty && res.placeFound ? res.items : [];
  }
}

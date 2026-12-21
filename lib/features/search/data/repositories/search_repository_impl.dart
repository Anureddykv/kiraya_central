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
    this.relaxed = const [],
    this.placeFound = true,
  });

  final List<DemoListing> items;
  final int total;
  final int page;
  final int totalPages;

  /// Filters the server dropped because they left nothing to show.
  final List<String> relaxed;

  /// False when the place searched is not on the map, so the results ignore it.
  final bool placeFound;
}

/// A place offered while typing. [resolve] it for the full address.
class PlaceSuggestion {
  const PlaceSuggestion({required this.id, required this.label, this.secondary = '', this.place});

  final String id;
  final String label;
  final String secondary;
  final PlaceDetails? place;

  String get text => secondary.isEmpty ? label : '$label, $secondary';

  factory PlaceSuggestion.fromJson(Map<String, dynamic> j) => PlaceSuggestion(
        id: '${j['id'] ?? ''}',
        label: '${j['label'] ?? ''}',
        secondary: '${j['secondary'] ?? ''}',
        place: j['place'] is Map<String, dynamic>
            ? PlaceDetails.fromJson(j['place'] as Map<String, dynamic>)
            : null,
      );
}

class PlaceDetails {
  const PlaceDetails({
    required this.address,
    required this.city,
    required this.state,
    required this.zip,
    required this.lat,
    required this.lng,
  });

  final String address;
  final String city;
  final String state;
  final String zip;
  final double lat;
  final double lng;

  factory PlaceDetails.fromJson(Map<String, dynamic> j) => PlaceDetails(
        address: '${j['address'] ?? ''}',
        city: '${j['city'] ?? ''}',
        state: '${j['state'] ?? ''}',
        zip: '${j['zip'] ?? ''}',
        lat: (j['lat'] as num).toDouble(),
        lng: (j['lng'] as num).toDouble(),
      );
}

class SearchRepositoryImpl {
  SearchRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient.instance;

  final ApiClient _apiClient;

  /// The website's search. Values are the API's own codes; lists are comma separated.
  Future<SearchResultData> searchProperties({
    int page = 1,
    int perPage = 10,
    String? type,
    String? near,
    String? sort,
    String? query,
    String? propertyType,
    String? beds,
    String? baths,
    String? furnishing,
    int? minPrice,
    int? maxPrice,
  }) async {
    final params = <String, dynamic>{
      'page': page,
      'perPage': perPage,
      'type': ?type,
      'near': ?near,
      'sort': ?sort,
      'q': ?query,
      'propertyType': ?propertyType,
      'beds': ?beds,
      'baths': ?baths,
      'furnishing': ?furnishing,
      'minPrice': ?minPrice,
      'maxPrice': ?maxPrice,
    }..removeWhere((_, v) => v == '');

    final response = await _apiClient.get<Map<String, dynamic>>(
      AppConfig.instance.propertiesUrl,
      queryParameters: params,
    );
    final data = response.data ?? {};
    final items = [
      for (final j in data['items'] as List? ?? const [])
        DemoListing.fromJson(j as Map<String, dynamic>),
    ];
    final total = (data['total'] as num?)?.toInt() ?? items.length;
    return SearchResultData(
      items: items,
      total: total,
      page: page,
      totalPages: (total / perPage).ceil(),
      relaxed: [for (final r in data['relaxed'] as List? ?? const []) '$r'],
      placeFound: data['nearFound'] != false,
    );
  }

  Future<DemoListing?> getPropertyDetails(String type, String id) async {
    final response = await _apiClient.get<Map<String, dynamic>>(
      '${AppConfig.instance.listingsUrl}/$type/$id',
    );
    final data = response.data;
    return data == null ? null : DemoListing.fromJson(data);
  }

  /// Places as you type. [session] groups the calls of one search, which is how
  /// Google bills them. A failed lookup offers nothing: an address can always be typed.
  Future<List<PlaceSuggestion>> getPlaceSuggestions(
    String query,
    String session, {
    bool areas = false,
  }) async {
    final trimmed = query.trim();
    if (trimmed.length < 2 || trimmed.length > 120) return [];
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        AppConfig.instance.placesUrl,
        queryParameters: {
          'q': trimmed,
          'session': session,
          if (areas) 'areas': 1,
        },
      );
      return [
        for (final j in response.data?['items'] as List? ?? const [])
          PlaceSuggestion.fromJson(j as Map<String, dynamic>),
      ];
    } catch (e) {
      debugPrint('[SEARCH] places: ${e.runtimeType}');
      return [];
    }
  }

  /// The full address and map point of a picked suggestion, or null.
  Future<PlaceDetails?> resolvePlace(PlaceSuggestion suggestion, String session) async {
    if (suggestion.place != null) return suggestion.place;
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(
        AppConfig.instance.placesUrl,
        queryParameters: {'id': suggestion.id, 'session': session},
      );
      final place = response.data?['place'];
      return place is Map<String, dynamic> ? PlaceDetails.fromJson(place) : null;
    } catch (e) {
      debugPrint('[SEARCH] place: ${e.runtimeType}');
      return null;
    }
  }

  /// Every choice list the forms and filters show.
  Future<Map<String, dynamic>> getOptions() async =>
      (await _apiClient.get<Map<String, dynamic>>(AppConfig.instance.optionsUrl)).data ?? {};
}

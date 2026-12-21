import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/features/profile/data/models/profile_models.dart';

class ProfileRepositoryImpl {
  ProfileRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  String get _me => '${AppConfig.instance.mobileApiUrl}/me';

  Future<Map<String, dynamic>> _get(String path) async =>
      (await _api.get<Map<String, dynamic>>('$_me/$path')).data ?? {};

  Future<UserProfile> getProfile() async =>
      UserProfile.fromJson(await _get('profile'));

  Future<UserProfile> updateProfile(UserProfile profile) async {
    final res = await _api.put<Map<String, dynamic>>(
      '$_me/profile',
      data: profile.toJson(),
    );
    return UserProfile.fromJson(res.data ?? {});
  }

  Future<(List<MyListing>, ListingQuota)> getMyListings() async {
    final data = await _get('listings');
    return (
      [
        for (final j in data['items'] as List? ?? const [])
          MyListing.fromJson(j as Map<String, dynamic>),
      ],
      ListingQuota.fromJson(data['quota'] as Map<String, dynamic>? ?? const {}),
    );
  }

  Future<void> deleteListing(MyListing listing) =>
      _api.delete<dynamic>('$_me/listings/${listing.type}/${listing.id}');

  /// Visits other people asked for on my listings.
  Future<List<VisitRequest>> getVisitRequests() async => [
        for (final j in (await _get('visit-requests'))['items'] as List? ?? const [])
          VisitRequest.fromJson(j as Map<String, dynamic>),
      ];
}

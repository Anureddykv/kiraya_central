import 'package:dio/dio.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';

/// What the server made of a new listing.
class CreatedListing {
  const CreatedListing({
    required this.id,
    required this.type,
    required this.requiresPayment,
    required this.skippedFiles,
  });

  final String id;
  final String type;

  /// Saved but hidden until the listing fee is paid.
  final bool requiresPayment;

  /// Photos the server refused, with the reason. The listing is saved without them.
  final List<String> skippedFiles;

  factory CreatedListing.fromJson(Map<String, dynamic> j) => CreatedListing(
        id: '${j['id']}',
        type: '${j['type']}',
        requiresPayment: j['requiresPayment'] == true,
        skippedFiles: [for (final e in j['uploadErrors'] as List? ?? const []) '$e'],
      );
}

class Amenity {
  const Amenity(this.id, this.name);
  final int id;
  final String name;
}

class PropertyListingRepositoryImpl {
  PropertyListingRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  String get _url => '${AppConfig.instance.mobileApiUrl}/me/listings';

  /// The states and amenities a listing can have.
  Future<(List<String>, List<Amenity>)> getChoices() async {
    final data =
        (await _api.get<Map<String, dynamic>>(AppConfig.instance.optionsUrl)).data ?? {};
    return (
      [for (final s in data['states'] as List? ?? const []) '$s'],
      [
        for (final group in data['amenityGroups'] as List? ?? const [])
          for (final a in (group as Map)['items'] as List)
            Amenity((a as Map)['id'] as int, '${a['name']}'),
      ],
    );
  }

  Future<CreatedListing> createListing(PropertyDraft draft) async {
    final form = FormData.fromMap(
      draft.toFields(),
      // Repeats a field per value, as the server reads it ("photos", not "photos[]").
      ListFormat.multi,
    );
    for (final path in draft.photos) {
      form.files.add(MapEntry('photos', await MultipartFile.fromFile(path)));
    }
    final res = await _api.post<Map<String, dynamic>>(
      _url,
      data: form,
      // Photos over a phone connection take far longer than an ordinary call.
      options: Options(
        sendTimeout: const Duration(minutes: 5),
        receiveTimeout: const Duration(minutes: 2),
      ),
    );
    return CreatedListing.fromJson(res.data ?? {});
  }

  /// Starts the listing fee: what Razorpay's checkout needs.
  Future<Map<String, dynamic>> startPayment(String type, String id) async =>
      (await _api.post<Map<String, dynamic>>('$_url/$type/$id/payment')).data ?? {};

  /// `success`, `failed` or `pending`, decided by the server from Razorpay's signature.
  Future<String> verifyPayment(Map<String, String> result) async {
    final res = await _api.post<Map<String, dynamic>>(
      '${AppConfig.instance.mobileApiUrl}/payments/verify',
      data: result,
    );
    return '${res.data?['status']}';
  }
}

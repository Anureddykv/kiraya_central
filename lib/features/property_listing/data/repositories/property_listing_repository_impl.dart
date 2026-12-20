import 'package:dio/dio.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/features/property_listing/domain/entities/property_draft.dart';

/// What the server made of a new or edited listing.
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

  /// Photos and videos the server refused, with the reason. The listing is saved without them.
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

  /// [onSent] is called once every byte is out: from then on the listing may be
  /// saved even when no answer comes back.
  Future<CreatedListing> createListing(PropertyDraft draft, {void Function()? onSent}) async =>
      CreatedListing.fromJson(
        (await _api.post<Map<String, dynamic>>(
              _url,
              data: await _form(draft),
              options: _upload,
              onSendProgress: _whenSent(onSent),
            ))
                .data ??
            {},
      );

  Future<PropertyDraft> getForEditing(String type, String id) async =>
      PropertyDraft.fromListing(
        (await _api.get<Map<String, dynamic>>('$_url/$type/$id')).data ?? {},
      );

  /// Replaces the whole listing. Switching between rent and sale moves it, so
  /// the answer says where it is now.
  Future<CreatedListing> updateListing(
    String type,
    String id,
    PropertyDraft draft, {
    void Function()? onSent,
  }) async =>
      CreatedListing.fromJson(
        (await _api.put<Map<String, dynamic>>(
              '$_url/$type/$id',
              data: await _form(draft),
              options: _upload,
              onSendProgress: _whenSent(onSent),
            ))
                .data ??
            {},
      );

  Future<void> deletePhoto(String type, String id, int photoId) =>
      _api.delete<dynamic>('$_url/$type/$id/photos/$photoId');

  Future<void> deleteVideo(String type, String id, int videoId) =>
      _api.delete<dynamic>('$_url/$type/$id/videos/$videoId');

  Future<FormData> _form(PropertyDraft draft) async {
    final form = FormData.fromMap(
      draft.toFields(),
      // Repeats a field per value, as the server reads it ("photos", not "photos[]").
      ListFormat.multi,
    );
    for (final path in draft.photos) {
      form.files.add(MapEntry('photos', await MultipartFile.fromFile(path)));
    }
    for (final path in draft.videos) {
      form.files.add(MapEntry('videos', await MultipartFile.fromFile(path)));
    }
    return form;
  }

  /// Photos and videos over a phone connection take far longer than an ordinary call.
  static final _upload = Options(
    sendTimeout: const Duration(minutes: 15),
    receiveTimeout: const Duration(minutes: 2),
  );

  static ProgressCallback? _whenSent(void Function()? onSent) =>
      onSent == null ? null : (sent, total) => sent >= total ? onSent() : null;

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

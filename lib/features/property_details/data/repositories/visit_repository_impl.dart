import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/shared/models/demo_listing.dart';

/// The parts of the day a visit can be asked for: the API's code -> its label.
const visitSlots = {
  'morning': 'Morning · 9am–12pm',
  'afternoon': 'Afternoon · 12–4pm',
  'evening': 'Evening · 4–8pm',
};

class VisitRepositoryImpl {
  VisitRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  /// [date] is `YYYY-MM-DD`. Emails the owner; works signed in or out.
  Future<void> requestVisit(
    DemoListing listing, {
    required String name,
    required String phone,
    required String date,
    required String slot,
    String? email,
  }) =>
      _api.post<dynamic>(
        '${AppConfig.instance.mobileApiUrl}/listings/${listing.type}/${listing.id}/visits',
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'preferredOn': date,
          'slot': slot,
          'email': ?email,
        },
      );
}

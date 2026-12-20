import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';

class EnquiryRepositoryImpl {
  EnquiryRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  /// Reaches the property management team, as the website's form does.
  Future<void> requestCallback({
    required String service,
    required String name,
    required String phone,
  }) =>
      _api.post<dynamic>(
        '${AppConfig.instance.mobileApiUrl}/enquiries',
        data: {'service': service, 'name': name.trim(), 'phone': phone.trim()},
      );
}

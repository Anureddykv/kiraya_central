import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/constants/app_strings.dart';
import 'package:kiraya_central/core/network/api_client.dart';

class EnquiryRepositoryImpl {
  EnquiryRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  /// Our service names -> the website's own codes, which the team's emails and
  /// admin filter go by. Property management as a whole has none.
  static const _codes = {
    AppStrings.tenantFinding: 'tenant-finding',
    AppStrings.tenantVerification: 'tenant-verification',
    AppStrings.rentalAgreementsTitle: 'rental-agreements',
    AppStrings.rentCollection: 'rent-collection',
    AppStrings.maintenance: 'maintenance',
    AppStrings.inspections: 'inspections',
    AppStrings.nriPropertyManagement: 'nri',
  };

  /// Reaches the property management team, as the website's form does.
  Future<void> requestCallback({
    required String service,
    required String name,
    required String phone,
  }) =>
      _api.post<dynamic>(
        '${AppConfig.instance.mobileApiUrl}/enquiries',
        data: {
          'service': ?_codes[service],
          'name': name.trim(),
          'phone': phone.trim(),
        },
      );
}

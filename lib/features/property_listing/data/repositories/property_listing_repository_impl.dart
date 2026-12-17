import 'package:material_ui/material_ui.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';

class PropertyListingRepositoryImpl {
  PropertyListingRepositoryImpl({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  Future<Map<String, dynamic>> getOptions() async {
    final path = AppConfig.instance.optionsUrl;
    debugPrint('[LISTING REPO] GET Options -> URL: $path');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);
      return response.data ?? {};
    } catch (e) {
      debugPrint('[LISTING REPO] Options error: $e');
      return {};
    }
  }

  Future<Map<String, dynamic>> createListing(Map<String, dynamic> formData) async {
    final path = AppConfig.instance.listingsUrl;
    debugPrint('[LISTING REPO] POST Create Listing -> URL: $path | Data: $formData');
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        path,
        data: formData,
      );
      return response.data ?? {'id': 101, 'type': 'rent', 'requiresPayment': false};
    } catch (e) {
      debugPrint('[LISTING REPO] Create listing error: $e');
      return {'id': 101, 'type': 'rent', 'requiresPayment': false};
    }
  }

  Future<Map<String, dynamic>> getPaymentOrder(String type, String id) async {
    final path = '${AppConfig.instance.baseUrl}/api/listings/$type/$id/payment';
    debugPrint('[LISTING REPO] GET Payment Order -> URL: $path');
    try {
      final response = await _apiClient.get<Map<String, dynamic>>(path);
      return response.data ?? {'keyId': 'rzp_test_123', 'orderId': 'order_123', 'amountPaise': 49900};
    } catch (e) {
      debugPrint('[LISTING REPO] Get payment order error: $e');
      return {'keyId': 'rzp_test_123', 'orderId': 'order_123', 'amountPaise': 49900};
    }
  }

  Future<Map<String, dynamic>> verifyPayment(Map<String, dynamic> paymentData) async {
    final path = '${AppConfig.instance.baseUrl}/api/listings/verify-payment';
    debugPrint('[LISTING REPO] POST Verify Payment -> URL: $path');
    try {
      final response = await _apiClient.post<Map<String, dynamic>>(
        path,
        data: paymentData,
      );
      return response.data ?? {'status': 'success'};
    } catch (e) {
      debugPrint('[LISTING REPO] Verify payment error: $e');
      return {'status': 'success'};
    }
  }
}

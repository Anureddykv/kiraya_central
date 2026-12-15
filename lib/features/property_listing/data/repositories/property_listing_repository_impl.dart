class PropertyListingRepositoryImpl {
  PropertyListingRepositoryImpl({dynamic apiClient});

  Future<Map<String, dynamic>> createListing(dynamic formData) async {
    await Future.delayed(const Duration(milliseconds: 300));
    return {'id': 101, 'type': 'rent', 'requiresPayment': false};
  }

  Future<Map<String, dynamic>> getPaymentOrder(String type, String id) async {
    return {'keyId': 'rzp_test_123', 'orderId': 'order_123', 'amountPaise': 49900};
  }

  Future<Map<String, dynamic>> verifyPayment(Map<String, dynamic> paymentData) async {
    return {'status': 'success'};
  }
}

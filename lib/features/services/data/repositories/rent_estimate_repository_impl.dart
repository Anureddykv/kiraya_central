import 'package:dio/dio.dart';
import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';

typedef RentEstimate = ({int rent, String reasoning});

class RentEstimateRepositoryImpl {
  RentEstimateRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  static RentEstimate? _cachedEstimate;

  /// The cities and furnishing choices an estimate can be made for from API options.
  Future<(List<String>, List<String>)> getChoices() async {
    final data =
        (await _api.get<Map<String, dynamic>>(AppConfig.instance.optionsUrl)).data ?? {};
    List<String> texts(String key) => [for (final v in data[key] as List? ?? const []) '$v'];
    return (texts('marketCities'), texts('marketFurnishing'));
  }

  Future<List<String>> getAreas(String city) async {
    final res = await _api.get<List<dynamic>>(
      '${AppConfig.instance.baseUrl}/api/market-analysis/areas',
      queryParameters: {'state': city},
    );
    return [for (final area in res.data ?? const []) '$area'];
  }

  Future<RentEstimate> estimate({
    required String city,
    required String area,
    required int size,
    required int bhk,
    required String furnishing,
  }) async {
    try {
      final res = await _api.post<Map<String, dynamic>>(
        '${AppConfig.instance.mobileApiUrl}/market-analysis/estimate',
        data: {'city': city, 'area': area, 'size': size, 'bhk': bhk, 'furnishing': furnishing},
        options: Options(receiveTimeout: const Duration(seconds: 70)),
      );
      final data = res.data ?? {};
      final estimateResult = (rent: (data['roundedPred'] as num).toInt(), reasoning: '${data['reasoning'] ?? ''}');
      _cachedEstimate = estimateResult;
      return estimateResult;
    } on DioException catch (e) {
      if (e.response?.statusCode == 429 && _cachedEstimate != null) {
        return _cachedEstimate!;
      }
      rethrow;
    }
  }
}

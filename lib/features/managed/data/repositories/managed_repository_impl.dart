import 'package:kiraya_central/app/config/app_config.dart';
import 'package:kiraya_central/core/network/api_client.dart';
import 'package:kiraya_central/features/managed/data/models/managed_models.dart';

/// Properties Kiraya Central looks after, and the papers shared with their owner.
class ManagedRepositoryImpl {
  ManagedRepositoryImpl({ApiClient? apiClient})
      : _api = apiClient ?? ApiClient.instance;

  final ApiClient _api;

  Future<Map<String, dynamic>> _get(String path) async =>
      (await _api.get<Map<String, dynamic>>('${AppConfig.instance.mobileApiUrl}/me/$path'))
          .data ??
      {};

  Future<List<T>> _items<T>(String path, T Function(Map<String, dynamic>) read) async => [
        for (final j in (await _get(path))['items'] as List? ?? const [])
          read(j as Map<String, dynamic>),
      ];

  Future<List<ManagedProperty>> getProperties() =>
      _items('managed', ManagedProperty.fromJson);

  Future<ManagedPropertyDetails> getProperty(String id) async =>
      ManagedPropertyDetails.fromJson(await _get('managed/$id'));

  /// [type] is `rent`, `sell`, or `watch` for a managed property.
  Future<(List<ReportSummary>, List<PropertyDocument>)> getPapers(String type, String id) async {
    final reports = _items('properties/$type/$id/reports', ReportSummary.fromJson);
    final documents = _items('properties/$type/$id/documents', PropertyDocument.fromJson);
    // Future.wait passes on the first failure itself, so its reason can be shown.
    await Future.wait([reports, documents]);
    return (await reports, await documents);
  }

  Future<PropertyReport> getReport(String id) async =>
      PropertyReport.fromJson(await _get('reports/$id'));
}

import '../../../auth/data/api_http_client.dart';

class GetUsageStatsService {
  const GetUsageStatsService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() => _api.get('users/usage-stats');
}

import '../../../auth/data/api_http_client.dart';

class GetDesignerProfileService {
  const GetDesignerProfileService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() => _api.get('designers/profile');
}

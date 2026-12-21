import '../../../auth/data/api_http_client.dart';

class DesignerLogoutService {
  const DesignerLogoutService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() async {
    try {
      return await _api.post('designers/logout', {});
    } finally {
      _api.setAuthToken(null);
    }
  }
}

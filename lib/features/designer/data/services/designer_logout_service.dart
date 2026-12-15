import '../../../auth/data/api_http_client.dart';

class DesignerLogoutService {
  const DesignerLogoutService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() async {
    final response = await _api.post('designers/logout', {});
    _api.setAuthToken(null);
    return response;
  }
}

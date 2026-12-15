import '../../../auth/data/api_http_client.dart';

class LogoutService {
  const LogoutService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() async {
    final response = await _api.post('users/logout', {});
    _api.setAuthToken(null);
    return response;
  }
}

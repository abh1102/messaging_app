import '../../../auth/data/api_http_client.dart';

class DesignerLoginService {
  const DesignerLoginService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call({
    required String email,
    required String password,
  }) async {
    final response = await _api.post('designers/login', {
      'Email': email,
      'Password': password,
    });
    _api.setAuthToken(
      ApiHttpClient.findString(response, const [
        'token',
        'Token',
        'accessToken',
        'AccessToken',
      ]),
    );
    return response;
  }
}

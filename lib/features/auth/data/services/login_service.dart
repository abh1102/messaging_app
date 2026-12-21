import '../api_http_client.dart';

class LoginService {
  const LoginService(this._api);

  final ApiHttpClient _api;

  Future<Map<String, dynamic>> login({
    required String phone,
    required String password,
    bool rememberMe = true,
  }) async {
    final response = await _api.post('users/login', {
      'Phone': ApiHttpClient.phoneValue(phone),
      'Password': password,
    });
    _api.setAuthToken(
      ApiHttpClient.findString(response, const [
        'token',
        'Token',
        'accessToken',
        'AccessToken',
      ]),
      persist: rememberMe,
    );
    return response;
  }
}

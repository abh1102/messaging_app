import '../api_http_client.dart';

class ForgotPasswordService {
  const ForgotPasswordService(this._api);

  final ApiHttpClient _api;

  Future<Map<String, dynamic>> sendCode(String identifier) {
    final normalized = identifier.trim();
    return _api.post('users/forgot-password', {
      'Identifier': normalized,
      if (normalized.contains('@')) 'Email': normalized,
      if (!normalized.contains('@'))
        'Phone': ApiHttpClient.phoneValue(normalized),
    });
  }
}

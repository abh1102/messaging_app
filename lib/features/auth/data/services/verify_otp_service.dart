import '../api_http_client.dart';

class VerifyOtpService {
  const VerifyOtpService(this._api);

  final ApiHttpClient _api;

  Future<Map<String, dynamic>> verify({
    required String identifier,
    required String otp,
  }) {
    final normalized = identifier.trim();
    return _api.post('users/verify-otp', {
      'Identifier': normalized,
      if (normalized.contains('@')) 'Email': normalized,
      if (!normalized.contains('@'))
        'Phone': ApiHttpClient.phoneValue(normalized),
      'Otp': otp,
    });
  }
}

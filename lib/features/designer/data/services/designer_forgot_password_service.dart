import '../../../auth/data/api_http_client.dart';

class DesignerForgotPasswordService {
  const DesignerForgotPasswordService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call({
    required String email,
    required String phone,
  }) => _api.post('designers/forgot-password', {
    'Email': email,
    'Phone': ApiHttpClient.phoneValue(phone),
  });
}

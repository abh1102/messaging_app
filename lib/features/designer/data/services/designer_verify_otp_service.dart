import '../../../auth/data/api_http_client.dart';

class DesignerVerifyOtpService {
  const DesignerVerifyOtpService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call({
    required String email,
    required String otp,
  }) => _api.post('designers/verify-otp', {'Email': email, 'Otp': otp});
}

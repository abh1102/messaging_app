import '../api_http_client.dart';

class ResetPasswordService {
  const ResetPasswordService(this._api);

  final ApiHttpClient _api;

  Future<Map<String, dynamic>> reset({
    required String resetToken,
    required String newPassword,
  }) => _api.post('users/reset-password', {
    'ResetToken': resetToken,
    'NewPassword': newPassword,
  });
}

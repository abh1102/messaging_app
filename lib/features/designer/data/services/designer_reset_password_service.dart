import '../../../auth/data/api_http_client.dart';

class DesignerResetPasswordService {
  const DesignerResetPasswordService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call({
    required String resetToken,
    required String newPassword,
  }) => _api.post('designers/reset-password', {
    'ResetToken': resetToken,
    'NewPassword': newPassword,
  });
}

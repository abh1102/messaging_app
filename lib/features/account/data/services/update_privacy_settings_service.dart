import '../../../auth/data/api_http_client.dart';

class UpdatePrivacySettingsService {
  const UpdatePrivacySettingsService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(Map<String, dynamic> settings) =>
      _api.put('users/privacy', settings);
}

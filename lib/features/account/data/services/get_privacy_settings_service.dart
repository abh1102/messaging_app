import '../../../auth/data/api_http_client.dart';

class GetPrivacySettingsService {
  const GetPrivacySettingsService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() => _api.get('users/privacy');
}

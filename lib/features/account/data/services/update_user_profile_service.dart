import '../../../auth/data/api_http_client.dart';

class UpdateUserProfileService {
  const UpdateUserProfileService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(Map<String, dynamic> profile) =>
      _api.put('users/profile', profile);
}

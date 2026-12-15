import '../../../auth/data/api_http_client.dart';

class GetUserProfileService {
  const GetUserProfileService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() => _api.get('users/profile');
}

import '../api_http_client.dart';

class UsernameAvailabilityService {
  const UsernameAvailabilityService(this._api);

  final ApiHttpClient _api;

  Future<Map<String, dynamic>> check(String username) =>
      _api.get('users/check-username', query: {'username': username});
}

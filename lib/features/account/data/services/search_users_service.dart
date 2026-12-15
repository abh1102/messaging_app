import '../../../auth/data/api_http_client.dart';

class SearchUsersService {
  const SearchUsersService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String query) =>
      _api.get('users/search', query: {'query': query});
}

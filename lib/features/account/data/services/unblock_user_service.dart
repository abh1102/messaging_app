import '../../../auth/data/api_http_client.dart';

class UnblockUserService {
  const UnblockUserService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String userId) =>
      _api.post('users/unblock/${Uri.encodeComponent(userId)}', {});
}

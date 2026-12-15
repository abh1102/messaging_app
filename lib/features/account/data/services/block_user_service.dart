import '../../../auth/data/api_http_client.dart';

class BlockUserService {
  const BlockUserService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String userId) =>
      _api.post('users/block/${Uri.encodeComponent(userId)}', {});
}

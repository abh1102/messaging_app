import '../../../auth/data/api_http_client.dart';

class CreatePrivateChatService {
  const CreatePrivateChatService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String username) =>
      _api.post('chat/private', {'Username': username});
}

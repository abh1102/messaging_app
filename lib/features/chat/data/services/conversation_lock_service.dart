import '../../../auth/data/api_http_client.dart';

class ConversationLockService {
  const ConversationLockService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> lock(String conversationId, String password) =>
      _api.post('chat/${Uri.encodeComponent(conversationId)}/lock', {
        'Password': password,
      });

  Future<Map<String, dynamic>> unlock(String conversationId, String password) =>
      _api.delete('chat/${Uri.encodeComponent(conversationId)}/lock', {
        'Password': password,
      });
}

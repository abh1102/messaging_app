import '../../../auth/data/api_http_client.dart';

class MarkConversationReadService {
  const MarkConversationReadService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String conversationId) =>
      _api.put('chat/${Uri.encodeComponent(conversationId)}/read', const {});
}

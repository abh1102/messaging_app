import '../../../auth/data/api_http_client.dart';

class EditMessageService {
  const EditMessageService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(
    String conversationId,
    String messageId,
    String content,
  ) => _api.put(
    'chat/${Uri.encodeComponent(conversationId)}/messages/'
    '${Uri.encodeComponent(messageId)}',
    {'Content': content},
  );
}

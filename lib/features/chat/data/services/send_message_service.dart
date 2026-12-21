import '../../../auth/data/api_http_client.dart';

class SendMessageService {
  const SendMessageService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(
    String conversationId,
    Map<String, dynamic> body,
  ) => _api.post('chat/${Uri.encodeComponent(conversationId)}/messages', body);
}

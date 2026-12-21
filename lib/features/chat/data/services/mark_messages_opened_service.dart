import '../../../auth/data/api_http_client.dart';

class MarkMessagesOpenedService {
  const MarkMessagesOpenedService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(List<String> messageIds) =>
      _api.put('chat/messages/open', {'messageIds': messageIds});
}

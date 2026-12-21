import '../../../auth/data/api_http_client.dart';

class GetMessagesService {
  const GetMessagesService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(
    String conversationId, {
    int page = 1,
    int limit = 50,
  }) => _api.get(
    'chat/${Uri.encodeComponent(conversationId)}/messages',
    query: {'page': '$page', 'limit': '$limit'},
  );
}

import '../../../auth/data/api_http_client.dart';

class GetChatMediaService {
  const GetChatMediaService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call({
    String type = 'media',
    String sentBy = 'all',
    String sortBy = 'newest',
    String? conversationId,
  }) => _api.get(
    'chat/media',
    query: {
      'type': type,
      'sentBy': sentBy,
      'sortBy': sortBy,
      if (conversationId != null && conversationId.isNotEmpty)
        'conversationId': conversationId,
    },
  );
}

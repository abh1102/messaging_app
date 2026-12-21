import '../../../auth/data/api_http_client.dart';

class ArchiveConversationService {
  const ArchiveConversationService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(
    String conversationId, {
    required bool isArchived,
    List<String>? conversationIds,
    bool all = false,
  }) => _api.put('chat/${Uri.encodeComponent(conversationId)}/archive', {
    if (all)
      'all': true
    else
      'conversationIds': conversationIds ?? [conversationId],
    'isArchived': isArchived,
  });
}

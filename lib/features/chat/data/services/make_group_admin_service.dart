import '../../../auth/data/api_http_client.dart';

class MakeGroupAdminService {
  const MakeGroupAdminService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String conversationId, String userId) =>
      _api.put('chat/group/${Uri.encodeComponent(conversationId)}/admin', {
        'UserId': userId,
      });
}

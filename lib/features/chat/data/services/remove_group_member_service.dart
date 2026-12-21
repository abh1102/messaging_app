import '../../../auth/data/api_http_client.dart';

class RemoveGroupMemberService {
  const RemoveGroupMemberService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String conversationId, String userId) =>
      _api.delete(
        'chat/group/${Uri.encodeComponent(conversationId)}/members/'
        '${Uri.encodeComponent(userId)}',
      );
}

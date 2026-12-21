import '../../../auth/data/api_http_client.dart';

class LeaveGroupService {
  const LeaveGroupService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String conversationId) => _api.post(
    'chat/group/${Uri.encodeComponent(conversationId)}/leave',
    const {},
  );
}

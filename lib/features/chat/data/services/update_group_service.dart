import '../../../auth/data/api_http_client.dart';

class UpdateGroupService {
  const UpdateGroupService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(
    String conversationId,
    Map<String, dynamic> body,
  ) => _api.patch('chat/group/${Uri.encodeComponent(conversationId)}', body);
}

import '../../../auth/data/api_http_client.dart';

class AddGroupMembersService {
  const AddGroupMembersService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(
    String conversationId, {
    required List<String> participantPhones,
    required bool allowReadOldMessages,
  }) => _api.post('chat/group/${Uri.encodeComponent(conversationId)}/members', {
    'ParticipantPhones': participantPhones,
    'AllowReadOldMessages': allowReadOldMessages,
  });
}

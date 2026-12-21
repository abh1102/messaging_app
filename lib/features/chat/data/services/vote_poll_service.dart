import '../../../auth/data/api_http_client.dart';

class VotePollService {
  const VotePollService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String messageId, int optionIndex) =>
      _api.post('chat/messages/${Uri.encodeComponent(messageId)}/poll/vote', {
        'optionIndex': optionIndex,
      });
}

import '../../../auth/data/api_http_client.dart';

class GetPollDetailsService {
  const GetPollDetailsService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String messageId) =>
      _api.get('chat/messages/${Uri.encodeComponent(messageId)}/poll');
}

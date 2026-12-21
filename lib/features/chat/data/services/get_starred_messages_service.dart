import '../../../auth/data/api_http_client.dart';

class GetStarredMessagesService {
  const GetStarredMessagesService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() => _api.get('chat/messages/starred');
}

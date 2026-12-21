import '../../../auth/data/api_http_client.dart';

class GetDeclinedMessageRequestsService {
  const GetDeclinedMessageRequestsService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() => _api.get('chat/requests/declined');
}

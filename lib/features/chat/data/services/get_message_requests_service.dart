import '../../../auth/data/api_http_client.dart';

class GetMessageRequestsService {
  const GetMessageRequestsService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call() => _api.get('chat/requests');
}

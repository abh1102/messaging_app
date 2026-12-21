import '../../../auth/data/api_http_client.dart';

class DeclineMessageRequestService {
  const DeclineMessageRequestService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(String requestId) => _api.post(
    'chat/requests/${Uri.encodeComponent(requestId)}/decline',
    const {},
  );
}

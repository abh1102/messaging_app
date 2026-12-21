import '../../../auth/data/api_http_client.dart';

class CreateGroupService {
  const CreateGroupService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call(Map<String, dynamic> body) =>
      _api.post('chat/group', body);
}

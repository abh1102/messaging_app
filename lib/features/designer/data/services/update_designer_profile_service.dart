import '../../../auth/data/api_http_client.dart';

class UpdateDesignerProfileService {
  const UpdateDesignerProfileService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call({
    required String name,
    required String phone,
    required String bio,
    required String gender,
    required String dob,
    String profilePic = '',
  }) => _api.put('designers/profile', {
    'Name': name,
    'Phone': ApiHttpClient.phoneValue(phone),
    'Bio': bio,
    'Gender': gender.toLowerCase(),
    'DOB': dob,
    'ProfilePic': profilePic,
  });
}

import '../../../auth/data/api_http_client.dart';

class DesignerSignupService {
  const DesignerSignupService(this._api);
  final ApiHttpClient _api;

  Future<Map<String, dynamic>> call({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String bio,
    required String gender,
    required String dob,
    String profilePic = '',
  }) async {
    final response = await _api.post('designers/signup', {
      'Name': name,
      'Email': email,
      'Password': password,
      'Phone': ApiHttpClient.phoneValue(phone),
      'Bio': bio,
      'Gender': gender.toLowerCase(),
      'DOB': dob,
      'ProfilePic': profilePic,
    });
    _api.setAuthToken(
      ApiHttpClient.findString(response, const [
        'token',
        'Token',
        'accessToken',
        'AccessToken',
      ]),
    );
    return response;
  }
}

import '../api_http_client.dart';

class SignupService {
  const SignupService(this._api);

  final ApiHttpClient _api;

  Future<Map<String, dynamic>> signup({
    required String name,
    required String username,
    required String email,
    required String phone,
    required String password,
    required String gender,
    required String dob,
  }) async {
    final response = await _api.post('users/signup', {
      'Phone': ApiHttpClient.phoneValue(phone),
      'Name': name,
      'Password': password,
      'About': '',
      'ProfilePic': '',
      'Email': email,
      'Username': username,
      'Gender': gender.toLowerCase(),
      'DOB': dob,
      'AccountType': 'normal',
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

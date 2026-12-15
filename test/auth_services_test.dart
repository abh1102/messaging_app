import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:messaging_app/features/auth/data/api_http_client.dart';
import 'package:messaging_app/features/auth/data/services/forgot_password_service.dart';
import 'package:messaging_app/features/auth/data/services/login_service.dart';
import 'package:messaging_app/features/auth/data/services/reset_password_service.dart';
import 'package:messaging_app/features/auth/data/services/signup_service.dart';
import 'package:messaging_app/features/auth/data/services/username_availability_service.dart';
import 'package:messaging_app/features/auth/data/services/verify_otp_service.dart';

void main() {
  test('login service calls the login endpoint with login fields', () async {
    late http.Request request;
    final service = LoginService(
      ApiHttpClient(
        client: MockClient((value) async {
          request = value;
          return http.Response('{}', 200);
        }),
      ),
    );

    await service.login(phone: '9876543211', password: 'password123');

    expect(request.url.path, '/v1/api/users/login');
    expect(jsonDecode(request.body), {
      'Phone': 9876543211,
      'Password': 'password123',
    });
  });

  test('signup service sends the collection signup fields', () async {
    late http.Request request;
    final service = SignupService(
      ApiHttpClient(
        client: MockClient((value) async {
          request = value;
          return http.Response('{}', 201);
        }),
      ),
    );

    await service.signup(
      name: 'Rajnish',
      username: 'raj',
      email: 'raj@example.com',
      phone: '9876543211',
      password: 'password123',
      gender: 'Male',
      dob: '15/08/1998',
    );

    expect(request.url.path, '/v1/api/users/signup');
    expect(jsonDecode(request.body), {
      'Phone': 9876543211,
      'Name': 'Rajnish',
      'Password': 'password123',
      'About': '',
      'ProfilePic': '',
      'Email': 'raj@example.com',
      'Username': 'raj',
      'Gender': 'male',
      'DOB': '15/08/1998',
      'AccountType': 'normal',
    });
  });

  test('username service sends the expected query parameter', () async {
    late Uri uri;
    final service = UsernameAvailabilityService(
      ApiHttpClient(
        client: MockClient((request) async {
          uri = request.url;
          return http.Response('{}', 200);
        }),
      ),
    );

    await service.check('saanbit_user');

    expect(uri.path, '/v1/api/users/check-username');
    expect(uri.queryParameters, {'username': 'saanbit_user'});
  });

  test('password recovery services use their individual endpoints', () async {
    final requests = <http.Request>[];
    final api = ApiHttpClient(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response('{}', 200);
      }),
    );

    await ForgotPasswordService(api).sendCode('9876543210');
    await VerifyOtpService(api).verify(identifier: '9876543210', otp: '123456');
    await ResetPasswordService(
      api,
    ).reset(resetToken: 'reset-token', newPassword: 'new-password');

    expect(requests.map((request) => request.url.path), [
      '/v1/api/users/forgot-password',
      '/v1/api/users/verify-otp',
      '/v1/api/users/reset-password',
    ]);
  });
}

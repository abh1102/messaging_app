import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:messaging_app/app/app.dart';
import 'package:messaging_app/app/routes/app_routes.dart';
import 'package:messaging_app/features/auth/data/api_http_client.dart';

ApiHttpClient _fakeApi() =>
    ApiHttpClient(client: MockClient((_) async => http.Response('{}', 200)));

void main() {
  testWidgets('designer portal follows the shared login/signup flow', (
    tester,
  ) async {
    Get.reset();
    await tester.pumpWidget(SaanbitApp(apiHttpClient: _fakeApi()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Designer portal'));
    await tester.tap(find.text('Designer portal'));
    await tester.pumpAndSettle();
    expect(find.text('Designer Login'), findsOneWidget);
    expect(find.text('User Portal'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Become a Designer'), findsOneWidget);
    expect(find.text('Already have an account?'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Designer Login'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'designer@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();
    expect(find.text('Designer Profile'), findsOneWidget);

    await tester.ensureVisible(find.text('User Portal'));
    await tester.tap(find.text('User Portal'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);
  });

  testWidgets('settings account route exposes user API tabs', (tester) async {
    Get.reset();
    await tester.pumpWidget(SaanbitApp(apiHttpClient: _fakeApi()));
    await tester.pumpAndSettle();
    Get.toNamed(AppRoutes.home);
    await tester.pumpAndSettle();
    Get.toNamed(AppRoutes.setting('account'));
    await tester.pumpAndSettle();

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Privacy'), findsOneWidget);
    expect(find.text('Find users'), findsOneWidget);
    expect(find.text('Usage'), findsOneWidget);
  });
}

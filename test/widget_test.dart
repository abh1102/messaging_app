import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:messaging_app/app/app.dart';
import 'package:messaging_app/app/routes/app_routes.dart';
import 'package:messaging_app/features/auth/data/api_http_client.dart';

void main() {
  testWidgets('Saanbit opens the native login screen', (tester) async {
    await tester.pumpWidget(const SaanbitApp());
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign Up'));
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create Your Account'), findsOneWidget);
    expect(find.text('Find / Buy'), findsOneWidget);
  });

  testWidgets(
    'home has four tabs and settings shows searchable account options',
    (tester) async {
      await tester.pumpWidget(const SaanbitApp());
      await tester.pumpAndSettle();
      Get.toNamed(AppRoutes.home);
      await tester.pumpAndSettle();

      expect(find.text('Chats'), findsNWidgets(2));
      expect(find.text('Calls'), findsOneWidget);
      expect(find.text('Updates'), findsOneWidget);
      expect(find.text('Settings'), findsOneWidget);
      expect(find.text('Communities'), findsNothing);

      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      final settingsScrollable = find.descendant(
        of: find.byKey(const ValueKey('settingsSectionsList')),
        matching: find.byType(Scrollable),
      );
      expect(find.text('Search settings'), findsOneWidget);
      expect(find.text('abhi'), findsOneWidget);
      expect(find.text('Account'), findsOneWidget);
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Privacy'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Color & Background Theme'),
        100,
        scrollable: settingsScrollable,
      );
      expect(find.text('Color & Background Theme'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Notifications'),
        100,
        scrollable: settingsScrollable,
      );
      expect(find.text('Notifications'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Storage and data'),
        100,
        scrollable: settingsScrollable,
      );
      expect(find.text('Storage and data'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.byType(TextField).last,
        100,
        scrollable: settingsScrollable,
      );
      await tester.enterText(find.byType(TextField).last, 'wallet');
      await tester.pumpAndSettle();
      expect(find.text('Wallet'), findsOneWidget);
      expect(find.text('Privacy'), findsNothing);

      await tester.tap(find.text('Wallet'));
      await tester.pumpAndSettle();
      expect(find.text('Add money, buy username & plans'), findsOneWidget);
    },
  );

  testWidgets('successful login navigates to the home screen', (tester) async {
    Get.reset();
    final requests = <http.Request>[];
    final api = ApiHttpClient(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(jsonEncode({'token': 'test-token'}), 200);
      }),
    );
    await tester.pumpWidget(SaanbitApp(apiHttpClient: api));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '1234567890');
    await tester.enterText(find.byType(TextFormField).at(1), 'demo-password');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    // Login request plus the chat conversations fetched on the home screen.
    expect(requests, hasLength(2));
    // The token set at login must survive the login-route disposal.
    expect(
      requests.last.headers['authorization'] ??
          requests.last.headers['Authorization'],
      'Bearer test-token',
    );
    expect(find.text('Chats'), findsNWidgets(2));
  });

  testWidgets('three-dot menu opens navigation drawer and routes menu items', (
    tester,
  ) async {
    await tester.pumpWidget(const SaanbitApp());
    await tester.pumpAndSettle();
    Get.toNamed(AppRoutes.home);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    expect(find.text('Meet'), findsOneWidget);
    expect(find.text('Status'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('0 items'), findsOneWidget);

    await tester.tap(find.text('Meet'));
    await tester.pumpAndSettle();
    expect(find.text('Meet is coming soon'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();

    final reopenedDrawerScrollable = find.descendant(
      of: find.byKey(const ValueKey('homeNavigationDrawerItems')),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(
      find.text('Message Requests'),
      120,
      scrollable: reopenedDrawerScrollable,
    );
    expect(find.text('Message Requests'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Starred'),
      120,
      scrollable: reopenedDrawerScrollable,
    );
    expect(find.text('Starred'), findsOneWidget);
  });
}

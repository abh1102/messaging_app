import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:messaging_app/app/app.dart';
import 'package:messaging_app/core/storage/session_store.dart';
import 'package:messaging_app/features/auth/data/api_http_client.dart';

void main() {
  testWidgets('restores a saved login and opens home with the auth token', (
    tester,
  ) async {
    Get.reset();
    final store = MemorySessionStore();
    await store.writeToken('saved-token');
    final requests = <http.Request>[];
    final api = ApiHttpClient(
      client: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode({
            'Success': true,
            'Data': [
              {
                '_id': 'conv-1',
                'title': 'Asha',
                'lastMessage': 'Hello from the API',
              },
            ],
          }),
          200,
        );
      }),
    );

    await tester.pumpWidget(
      SaanbitApp(apiHttpClient: api, sessionStore: store),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsNothing);
    expect(find.text('Chats'), findsWidgets);
    expect(find.text('Asha'), findsOneWidget);
    expect(requests, isNotEmpty);
    expect(
      requests.first.headers['authorization'] ??
          requests.first.headers['Authorization'],
      'Bearer saved-token',
    );
  });

  testWidgets('login saves the token and cached chats across app restarts', (
    tester,
  ) async {
    Get.reset();
    final store = MemorySessionStore();
    final loginRequests = <http.Request>[];
    final api = ApiHttpClient(
      client: MockClient((request) async {
        loginRequests.add(request);
        if (request.url.path.endsWith('/users/login')) {
          return http.Response(
            jsonEncode({
              'Success': true,
              'Data': {'Token': 'fresh-token'},
            }),
            200,
          );
        }
        if (request.url.path.endsWith('/chat/conversations')) {
          expect(request.headers['authorization'], 'Bearer fresh-token');
          return http.Response(
            jsonEncode({
              'Success': true,
              'Data': [
                {
                  '_id': 'conv-2',
                  'title': 'Saved Chat',
                  'lastMessage': 'Cached after restart',
                },
              ],
            }),
            200,
          );
        }
        return http.Response('{}', 200);
      }),
    );

    await tester.pumpWidget(
      SaanbitApp(apiHttpClient: api, sessionStore: store),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), '1234567890');
    await tester.enterText(find.byType(TextFormField).at(1), 'demo-password');
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Saved Chat'), findsOneWidget);
    expect(await store.readToken(), 'fresh-token');
    final cachedConversations = await store.readCache('chat.conversations');
    expect(cachedConversations, isNotNull);
    expect(cachedConversations, contains('Saved Chat'));

    // Simulate a cold app restart while the API is temporarily unavailable.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    Get.reset();

    final offlineRequests = <http.Request>[];
    final offlineApi = ApiHttpClient(
      client: MockClient((request) async {
        offlineRequests.add(request);
        return http.Response(
          jsonEncode({'Success': false, 'Message': 'Offline'}),
          503,
        );
      }),
    );
    await tester.pumpWidget(
      SaanbitApp(apiHttpClient: offlineApi, sessionStore: store),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsNothing);
    expect(find.text('Saved Chat'), findsOneWidget);
    expect(offlineRequests, isNotEmpty);
    expect(
      offlineRequests.first.headers['authorization'] ??
          offlineRequests.first.headers['Authorization'],
      'Bearer fresh-token',
    );
  });

  testWidgets('expired stored sessions clear local data and return to login', (
    tester,
  ) async {
    Get.reset();
    final store = MemorySessionStore();
    await store.writeToken('expired-token');
    await store.writeCache('chat.conversations', jsonEncode([]));
    final api = ApiHttpClient(
      client: MockClient(
        (_) async => http.Response(
          jsonEncode({'Success': false, 'Message': 'No token provided'}),
          401,
        ),
      ),
    );

    await tester.pumpWidget(
      SaanbitApp(apiHttpClient: api, sessionStore: store),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(await store.readToken(), isNull);
    expect(await store.readCache('chat.conversations'), isNull);

    Get.closeAllSnackbars();
    await tester.pumpAndSettle();
  });
}

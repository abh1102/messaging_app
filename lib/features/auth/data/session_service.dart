import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../../core/storage/session_store.dart';
import '../../../app/routes/app_routes.dart';
import 'api_http_client.dart';

/// Coordinates the in-memory API token with the persistent [SessionStore].
class SessionService extends GetxService {
  SessionService({required this.store, required this.api}) {
    api.onAuthTokenChanged = handleTokenChanged;
    api.onUnauthorized = handleUnauthorized;
    isAuthenticated.value = _hasToken(api.authToken);
  }

  final SessionStore store;
  final ApiHttpClient api;
  final isAuthenticated = false.obs;

  Future<void> _pendingWrites = Future<void>.value();
  bool _handlingUnauthorized = false;

  bool _hasToken(String? token) => token != null && token.trim().isNotEmpty;

  void handleTokenChanged(String? token, {bool persist = true}) {
    final normalized = token?.trim();
    if (!_hasToken(normalized)) {
      isAuthenticated.value = false;
      _queue(() => store.clear());
      return;
    }

    isAuthenticated.value = true;
    if (!persist) {
      _queue(store.clear);
      return;
    }

    // A fresh login must not reuse the previous account's cached data.
    _queue(() async {
      await store.clearCache();
      await store.writeToken(normalized!);
    });
  }

  void handleUnauthorized() {
    if (_handlingUnauthorized || !isAuthenticated.value) return;
    _handlingUnauthorized = true;
    isAuthenticated.value = false;
    api.setAuthToken(null);
    final route = Get.currentRoute;
    if (route != AppRoutes.login &&
        route != AppRoutes.signup &&
        route != AppRoutes.designer) {
      Get.offAllNamed(AppRoutes.login);
      Get.snackbar(
        'Saanbit',
        'Your session expired. Please log in again.',
        snackPosition: SnackPosition.BOTTOM,
        margin: const EdgeInsets.all(16),
      );
    }
    _handlingUnauthorized = false;
  }

  /// Waits for pending token writes (for example before leaving login).
  Future<void> flush() => _pendingWrites;

  void _queue(Future<void> Function() action) {
    _pendingWrites = _pendingWrites.then((_) => action()).catchError((_) {});
  }
}

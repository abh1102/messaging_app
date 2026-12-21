import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/storage/session_store.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/data/api_http_client.dart';
import 'bindings/auth_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

class SaanbitApp extends StatefulWidget {
  const SaanbitApp({super.key, this.apiHttpClient, this.sessionStore});

  final ApiHttpClient? apiHttpClient;
  final SessionStore? sessionStore;

  @override
  State<SaanbitApp> createState() => _SaanbitAppState();
}

class _SaanbitAppState extends State<SaanbitApp> {
  late final ApiHttpClient _api;
  late final SessionStore _store;
  bool _ready = false;
  bool _authenticated = false;

  @override
  void initState() {
    super.initState();
    _api = widget.apiHttpClient ?? ApiHttpClient();
    _store = widget.sessionStore ?? SharedPreferencesSessionStore();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    var token = await _store.readToken();
    if (token == null || token.isEmpty) {
      final existing = _api.authToken?.trim();
      if (existing != null && existing.isNotEmpty) token = existing;
    }
    final restored = token?.trim();
    final hasSession = restored != null && restored.isNotEmpty;
    _api.restoreAuthToken(hasSession ? restored : null);
    if (!mounted) return;
    setState(() {
      _authenticated = hasSession;
      _ready = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const Scaffold(
          backgroundColor: AppColors.ink,
          body: Center(child: CircularProgressIndicator(color: AppColors.gold)),
        ),
      );
    }

    return GetMaterialApp(
      title: 'Saanbit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AuthBinding(apiClient: _api, sessionStore: _store),
      initialRoute: _authenticated ? AppRoutes.home : AppRoutes.login,
      getPages: AppPages.pages,
    );
  }
}

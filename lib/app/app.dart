import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../core/theme/app_theme.dart';
import '../features/auth/data/api_http_client.dart';
import 'bindings/auth_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

class SaanbitApp extends StatelessWidget {
  const SaanbitApp({super.key, this.apiHttpClient});

  final ApiHttpClient? apiHttpClient;

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Saanbit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialBinding: AuthBinding(apiClient: apiHttpClient),
      initialRoute: AppRoutes.login,
      getPages: AppPages.pages,
    );
  }
}

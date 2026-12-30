import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_logger.dart';

class AppConfig {
  const AppConfig._();

  static String get baseUrl {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  static Map<String, String> headers([String? token]) => {
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: headers(),
    ),
  )..interceptors.addAll([
      if (kDebugMode) ApiLogger(),
    ]);
}

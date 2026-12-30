import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'api_logger.dart';

class AppConfig {
  const AppConfig._();

  static String? _token;
  static VoidCallback? onUnauthorized;

  static String? get token => _token;

  static void setToken(String? value) {
    _token = (value == null || value.isEmpty) ? null : value;
  }

  static String get baseUrl => const String.fromEnvironment(
        'API_BASE_URL',
        defaultValue: 'http://localhost:8080',
      );

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      headers: const {'Content-Type': 'application/json'},
    ),
  )..interceptors.addAll([
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final currentToken = _token;
          if (currentToken != null) {
            options.headers['Authorization'] = 'Bearer $currentToken';
          }
          handler.next(options);
        },
        onError: (err, handler) {
          final path = err.requestOptions.path;
          final isAuthEntry =
              path == '/api/auth/login' || path == '/api/auth/register';
          if (err.response?.statusCode == 401 &&
              _token != null &&
              !isAuthEntry) {
            onUnauthorized?.call();
          }
          handler.next(err);
        },
      ),
      if (kDebugMode) ApiLogger(),
    ]);

  static String resolveImageUrl(String? raw) {
    final path = (raw ?? '').trim().replaceAll('\\', '/');
    if (path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    final cleanPath = path.startsWith('/') ? path.substring(1) : path;
    if (cleanPath.startsWith('assets/')) return cleanPath;
    if (cleanPath.startsWith('image_sach/')) return 'assets/$cleanPath';
    return '$baseUrl/$cleanPath';
  }

  static dynamic unwrapData(Response<dynamic> res) {
    final body = res.data;
    if (body is Map && body['success'] == true) {
      return body['data'];
    }
    throw Exception(
      body is Map
          ? (body['message'] ?? 'Yêu cầu thất bại')
          : 'Phản hồi không hợp lệ',
    );
  }

  static Exception parseError(
    DioException e, [
    String fallback = 'Yêu cầu thất bại',
  ]) {
    final body = e.response?.data;
    if (body is Map && body['message'] != null) {
      return Exception(body['message'].toString());
    }
    final code = e.response?.statusCode;
    return Exception(
      code != null ? '$fallback ($code)' : 'Không thể kết nối máy chủ',
    );
  }
}

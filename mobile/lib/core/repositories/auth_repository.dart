import 'package:dio/dio.dart';

import '../config/app_config.dart';

class AuthRepository {
  final Dio _dio = AppConfig.dio;

  Future<void> _post(String path, Map<String, dynamic> data) async {
    try {
      final res = await _dio.post(path, data: data);
      final body = res.data;
      if (body is Map && body['success'] == true) {
        return;
      }
      throw Exception(
        body is Map ? (body['message'] ?? 'Yêu cầu thất bại') : 'Phản hồi không hợp lệ',
      );
    } on DioException catch (e) {
      final body = e.response?.data;
      if (body is Map && body['message'] != null) {
        throw Exception(body['message'].toString());
      }
      final code = e.response?.statusCode;
      throw Exception(
        code != null ? 'Lỗi máy chủ ($code)' : 'Không thể kết nối máy chủ',
      );
    }
  }

  Future<void> login({
    required String tendn,
    required String pass,
  }) =>
      _post('/api/auth/login', {'tendn': tendn, 'pass': pass});

  Future<void> register({
    required String hoten,
    required String diachi,
    required String sodt,
    required String email,
    required String tendn,
    required String pass,
  }) =>
      _post('/api/auth/register', {
        'hoten': hoten,
        'diachi': diachi,
        'sodt': sodt,
        'email': email,
        'tendn': tendn,
        'pass': pass,
      });

  Future<void> logout() => _post('/api/auth/logout', {});
}

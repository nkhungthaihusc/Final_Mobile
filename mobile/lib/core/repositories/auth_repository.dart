import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/user_model.dart';

typedef AuthResult = ({String token, KhachHang user});

class AuthRepository {
  final Dio _dio = AppConfig.dio;

  Future<dynamic> _send(Future<Response<dynamic>> Function() request) async {
    try {
      return AppConfig.unwrapData(await request());
    } on DioException catch (e) {
      throw AppConfig.parseError(e);
    }
  }

  AuthResult _parseAuth(dynamic data) {
    final map = data as Map<String, dynamic>;
    final token = (map['token'] ?? '').toString();
    if (token.isEmpty) {
      throw Exception('Không nhận được mã xác thực');
    }
    return (
      token: token,
      user: KhachHang.fromJson(map['user'] as Map<String, dynamic>),
    );
  }

  Future<AuthResult> login({
    required String tendn,
    required String pass,
  }) async {
    final data = await _send(
      () => _dio.post('/api/auth/login', data: {'tendn': tendn, 'pass': pass}),
    );
    return _parseAuth(data);
  }

  Future<AuthResult> register({
    required String hoten,
    required String diachi,
    required String sodt,
    required String email,
    required String tendn,
    required String pass,
  }) async {
    final data = await _send(
      () => _dio.post('/api/auth/register', data: {
        'hoten': hoten,
        'diachi': diachi,
        'sodt': sodt,
        'email': email,
        'tendn': tendn,
        'pass': pass,
      }),
    );
    return _parseAuth(data);
  }

  Future<void> logout() async {
    await _send(() => _dio.post('/api/auth/logout'));
  }

  Future<KhachHang> me() async {
    final data = await _send(() => _dio.get('/api/auth/me'));
    return KhachHang.fromJson(data as Map<String, dynamic>);
  }

  Future<KhachHang> updateProfile({
    required String hoten,
    required String diachi,
    required String sodt,
    required String email,
  }) async {
    final data = await _send(
      () => _dio.put('/api/auth/profile', data: {
        'hoten': hoten,
        'diachi': diachi,
        'sodt': sodt,
        'email': email,
      }),
    );
    return KhachHang.fromJson(data as Map<String, dynamic>);
  }

  Future<void> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    await _send(
      () => _dio.put('/api/auth/change-password', data: {
        'oldPassword': oldPassword,
        'newPassword': newPassword,
      }),
    );
  }
}

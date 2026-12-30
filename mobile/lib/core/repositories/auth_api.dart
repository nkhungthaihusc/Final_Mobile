import 'package:dio/dio.dart';
import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
// add dependencies: cookie_jar, dio_cookie_manager

class AuthApi {
  late final Dio _dio;

  // Lưu cookie trong thời gian ứng dụng đang chạy
  final CookieJar _cookieJar = CookieJar();

  AuthApi({required String baseUrl}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );

    // Tự động lưu và gửi cookie JSESSIONID
    _dio.interceptors.add(
      CookieManager(_cookieJar),
    );
  }

  // Xử lý chung các yêu cầu POST
  Future<void> _post(
    String path,
    Map<String, dynamic> data,
  ) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
      );

      final result = response.data;

      if (result is Map && result['success'] == true) {
        return;
      }

      throw Exception(
        result is Map
            ? result['message'] ?? 'Yêu cầu thất bại.'
            : 'Phản hồi không hợp lệ từ máy chủ.',
      );

    } on DioException catch (e) {
      final result = e.response?.data;

      if (result is Map && result['message'] != null) {
        throw Exception(result['message']);
      }

      throw Exception(
        'Không thể kết nối máy chủ: ${e.message}',
      );
    }
  }

  // =========================
  // ĐĂNG NHẬP
  // =========================

  Future<void> login({
    required String tendn,
    required String pass,
  }) async {
    await _post(
      '/api/auth/login',
      {
        'tendn': tendn,
        'pass': pass,
      },
    );
  }

  // =========================
  // ĐĂNG KÝ
  // =========================

  Future<void> register({
    required String hoten,
    required String diachi,
    required String sodt,
    required String email,
    required String tendn,
    required String pass,
  }) async {
    await _post(
      '/api/auth/register',
      {
        'hoten': hoten,
        'diachi': diachi,
        'sodt': sodt,
        'email': email,
        'tendn': tendn,
        'pass': pass,
      },
    );
  }

  // =========================
  // ĐĂNG XUẤT
  // =========================

  Future<void> logout() async {
    await _post(
      '/api/auth/logout',
      {},
    );
  }
}
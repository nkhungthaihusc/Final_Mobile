import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';
import '../models/user_model.dart';
import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider() {
    AppConfig.onUnauthorized = _handleUnauthorized;
  }

  static const _tokenKey = 'jwt_token';

  final AuthRepository _repo = AuthRepository();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  KhachHang? user;
  bool dangXuLy = false;

  bool get daDangNhap => user != null && AppConfig.token != null;

  @override
  void dispose() {
    if (AppConfig.onUnauthorized == _handleUnauthorized) {
      AppConfig.onUnauthorized = null;
    }
    super.dispose();
  }

  Future<void> restoreSession() async {
    String? savedToken;
    try {
      savedToken = await _storage.read(key: _tokenKey);
    } catch (_) {
      return;
    }
    if (savedToken == null || savedToken.isEmpty || user != null) return;

    AppConfig.setToken(savedToken);
    try {
      final profile = await _repo.me();
      if (AppConfig.token != savedToken) return;
      user = profile;
      notifyListeners();
    } catch (_) {
      if (AppConfig.token == savedToken) {
        await _clearSession();
        notifyListeners();
      }
    }
  }

  Future<String?> login({
    required String tendn,
    required String pass,
  }) =>
      _authenticate(() => _repo.login(tendn: tendn, pass: pass));

  Future<String?> register({
    required String hoten,
    required String diachi,
    required String sodt,
    required String email,
    required String tendn,
    required String pass,
  }) =>
      _authenticate(
        () => _repo.register(
          hoten: hoten,
          diachi: diachi,
          sodt: sodt,
          email: email,
          tendn: tendn,
          pass: pass,
        ),
      );

  Future<String?> updateProfile({
    required String hoten,
    required String diachi,
    required String sodt,
    required String email,
  }) =>
      _runAction(() async {
        user = await _repo.updateProfile(
          hoten: hoten,
          diachi: diachi,
          sodt: sodt,
          email: email,
        );
      });

  Future<String?> changePassword({
    required String oldPassword,
    required String newPassword,
  }) =>
      _runAction(
        () => _repo.changePassword(
          oldPassword: oldPassword,
          newPassword: newPassword,
        ),
      );

  Future<void> logout() async {
    dangXuLy = true;
    notifyListeners();
    try {
      await _repo.logout();
    } catch (_) {
      // Stateless JWT: luôn xóa phiên cục bộ kể cả khi mạng lỗi.
    } finally {
      await _clearSession();
      dangXuLy = false;
      notifyListeners();
    }
  }

  Future<String?> _authenticate(Future<AuthResult> Function() action) =>
      _runAction(() async {
        final result = await action();
        AppConfig.setToken(result.token);
        user = result.user;
        try {
          await _storage.write(key: _tokenKey, value: result.token);
        } catch (_) {}
      });

  Future<String?> _runAction(Future<void> Function() action) async {
    dangXuLy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } catch (e) {
      return e.toString().replaceFirst('Exception: ', '');
    } finally {
      dangXuLy = false;
      notifyListeners();
    }
  }

  void _handleUnauthorized() {
    if (user == null && AppConfig.token == null) return;
    _clearSession();
    notifyListeners();
  }

  Future<void> _clearSession() async {
    AppConfig.setToken(null);
    user = null;
    try {
      await _storage.delete(key: _tokenKey);
    } catch (_) {}
  }
}

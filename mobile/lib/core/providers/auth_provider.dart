import 'package:flutter/foundation.dart';

import '../repositories/auth_repository.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repo = AuthRepository();

  bool daDangNhap = false;
  bool dangXuLy = false;

  Future<String?> login({
    required String tendn,
    required String pass,
  }) async {
    dangXuLy = true;
    notifyListeners();
    try {
      await _repo.login(tendn: tendn, pass: pass);
      daDangNhap = true;
      return null;
    } catch (e) {
      return _thongBaoLoi(e);
    } finally {
      dangXuLy = false;
      notifyListeners();
    }
  }

  Future<String?> register({
    required String hoten,
    required String diachi,
    required String sodt,
    required String email,
    required String tendn,
    required String pass,
  }) async {
    dangXuLy = true;
    notifyListeners();
    try {
      await _repo.register(
        hoten: hoten,
        diachi: diachi,
        sodt: sodt,
        email: email,
        tendn: tendn,
        pass: pass,
      );
      return null;
    } catch (e) {
      return _thongBaoLoi(e);
    } finally {
      dangXuLy = false;
      notifyListeners();
    }
  }

  Future<String?> logout() async {
    dangXuLy = true;
    notifyListeners();
    try {
      await _repo.logout();
      daDangNhap = false;
      return null;
    } catch (e) {
      return _thongBaoLoi(e);
    } finally {
      dangXuLy = false;
      notifyListeners();
    }
  }

  String _thongBaoLoi(Object e) => e.toString().replaceFirst('Exception: ', '');
}

import 'package:flutter/foundation.dart';

import '../models/sp_giohang.dart';
import '../repositories/gio_hang_repository.dart';

class GioHangProvider extends ChangeNotifier {
  final GioHangRepository _repo = GioHangRepository();

  List<SpGioHang> danhSach = [];
  bool dangTai = false;
  bool dangXuLy = false;
  String? loi;

  int get tongTien =>
      danhSach.where((sp) => sp.dachon).fold(0, (t, sp) => t + sp.thanhtien);

  int get tongSoLuong =>
      danhSach.where((sp) => sp.dachon).fold(0, (t, sp) => t + sp.soluong);

  bool get chonTatCa =>
      danhSach.isNotEmpty && danhSach.every((sp) => sp.dachon);

  bool get coMucDaChon => danhSach.any((sp) => sp.dachon);

  void clear() {
    danhSach = [];
    dangTai = false;
    dangXuLy = false;
    loi = null;
    notifyListeners();
  }

  Future<void> taiGioHang(int makh) async {
    dangTai = true;
    loi = null;
    notifyListeners();
    try {
      danhSach = await _repo.layGioHang(makh);
    } catch (e) {
      loi = _thongBaoLoi(e);
    }
    dangTai = false;
    notifyListeners();
  }

  Future<String?> themVaoGio(int makh, String masach, {int soluong = 1}) async {
    try {
      await _repo.themVaoGio(makh: makh, masach: masach, soluong: soluong);
      await taiGioHang(makh);
      return null;
    } catch (e) {
      return _thongBaoLoi(e);
    }
  }

  void chonSanPham(SpGioHang sp, bool value) {
    sp.dachon = value;
    notifyListeners();
  }

  void doiChonTatCa(bool value) {
    for (final sp in danhSach) {
      sp.dachon = value;
    }
    notifyListeners();
  }

  Future<String?> tangSoLuong(SpGioHang sp) => _capNhatSoLuong(sp, 1);

  Future<String?> giamSoLuong(SpGioHang sp) => _capNhatSoLuong(sp, -1);

  Future<String?> _capNhatSoLuong(SpGioHang sp, int delta) async {
    final slCu = sp.soluong;
    final slMoi = slCu + delta;
    if (slMoi < 1) return null;
    sp.soluong = slMoi;
    notifyListeners();
    if (sp.machitiethd == null) return null;
    try {
      await _repo.capNhatSoLuong(sp.machitiethd!, slMoi);
      return null;
    } catch (e) {
      sp.soluong = slCu;
      notifyListeners();
      return _thongBaoLoi(e);
    }
  }

  Future<String?> xoaMot(int index) async {
    final sp = danhSach.removeAt(index);
    notifyListeners();
    if (sp.machitiethd == null) return null;
    try {
      await _repo.xoaMot(sp.machitiethd!);
      return null;
    } catch (e) {
      danhSach.insert(index, sp);
      notifyListeners();
      return _thongBaoLoi(e);
    }
  }

  Future<String?> xoaTatCa(int makh) async {
    if (danhSach.isEmpty) return null;
    try {
      if (danhSach.any((sp) => sp.machitiethd != null)) {
        await _repo.xoaTatCa(makh);
      }
      danhSach.clear();
      notifyListeners();
      return null;
    } catch (e) {
      return _thongBaoLoi(e);
    }
  }

  Future<String?> xoaDaChon(int makh) async {
    final canXoa = danhSach.where((sp) => sp.dachon).toList();
    if (canXoa.isEmpty) return null;
    try {
      for (final sp in canXoa) {
        if (sp.machitiethd != null) await _repo.xoaMot(sp.machitiethd!);
      }
      danhSach.removeWhere((sp) => sp.dachon);
      notifyListeners();
      return null;
    } catch (e) {
      await taiGioHang(makh);
      return _thongBaoLoi(e);
    }
  }

  Future<String?> thanhToan(int makh) async {
    final dsChon = danhSach.where((sp) => sp.dachon).toList();
    if (dsChon.isEmpty || dangXuLy) return null;

    final dsMaChiTiet = dsChon
        .where((sp) => sp.machitiethd != null)
        .map((sp) => sp.machitiethd!)
        .toList();

    dangXuLy = true;
    notifyListeners();
    try {
      if (dsMaChiTiet.isNotEmpty) {
        await _repo.thanhToan(makh, dsMaChiTiet);
      }
      danhSach.removeWhere((sp) => sp.dachon);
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

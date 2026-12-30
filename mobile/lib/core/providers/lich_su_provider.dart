import 'package:flutter/foundation.dart';

import '../models/don_hang.dart';
import '../repositories/lich_su_repository.dart';

class LichSuProvider extends ChangeNotifier {
  final LichSuRepository _repo = LichSuRepository();

  List<DonHang> danhSach = [];
  bool dangTai = false;
  String? loi;

  void clear() {
    danhSach = [];
    dangTai = false;
    loi = null;
    notifyListeners();
  }

  Future<void> taiLichSu(int maKH) async {
    dangTai = true;
    loi = null;
    notifyListeners();
    try {
      danhSach = await _repo.layLichSu(maKH);
    } catch (e) {
      loi = e.toString().replaceFirst('Exception: ', '');
    } finally {
      dangTai = false;
      notifyListeners();
    }
  }
}

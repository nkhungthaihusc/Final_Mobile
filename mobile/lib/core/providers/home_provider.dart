import 'package:flutter/foundation.dart';

import '../models/book_model.dart';
import '../models/order_model.dart';
import '../repositories/book_repository.dart';
import '../repositories/lich_su_repository.dart';

class HomeProvider extends ChangeNotifier {
  final BookRepository _bookRepo = BookRepository();
  final LichSuRepository _lichSuRepo = LichSuRepository();

  List<BookCategory> categories = [];
  List<BookModel> books = [];
  OrderSummaryModel? latestOrder;
  bool dangTai = false;
  String? loi;
  int _bookRequestId = 0;

  Future<void> taiDuLieuTrangChu({
    int? makh,
    String? maLoai,
    String? search,
  }) async {
    final requestId = ++_bookRequestId;
    dangTai = true;
    loi = null;
    notifyListeners();
    try {
      final results = await Future.wait([
        _bookRepo.getCategories(),
        _bookRepo.getBooks(maLoai: maLoai, search: search),
      ]);
      if (requestId != _bookRequestId) return;
      categories = results[0] as List<BookCategory>;
      books = results[1] as List<BookModel>;
    } catch (e) {
      if (requestId != _bookRequestId) return;
      loi = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (requestId == _bookRequestId) {
        dangTai = false;
        notifyListeners();
      }
    }
    if (makh != null) {
      await taiDonMoiNhat(makh);
    }
  }

  Future<void> taiSach({String? maLoai, String? search}) async {
    final requestId = ++_bookRequestId;
    dangTai = true;
    loi = null;
    notifyListeners();
    try {
      final result = await _bookRepo.getBooks(maLoai: maLoai, search: search);
      if (requestId != _bookRequestId) return;
      books = result;
    } catch (e) {
      if (requestId != _bookRequestId) return;
      loi = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (requestId == _bookRequestId) {
        dangTai = false;
        notifyListeners();
      }
    }
  }

  Future<void> taiDonMoiNhat(int makh) async {
    try {
      latestOrder = await _lichSuRepo.layDonMoiNhat(makh);
      notifyListeners();
    } catch (_) {
      // Giữ nguyên giao diện Trang chủ nếu chưa tải được thẻ đơn gần nhất.
    }
  }

  void xoaDonMoiNhat() {
    if (latestOrder == null) return;
    latestOrder = null;
    notifyListeners();
  }
}

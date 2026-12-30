import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/sp_giohang.dart';

class GioHangRepository {
  final Dio _dio = AppConfig.dio;

  Future<List<SpGioHang>> layGioHang(int makh) async {
    try {
      final res = await _dio.get('/api/giohang/$makh');
      final data = res.data as List<dynamic>;
      return data
          .map((e) =>
              SpGioHang.fromJson(e as Map<String, dynamic>, AppConfig.baseUrl))
          .toList();
    } on DioException catch (e) {
      throw _loi(e, 'Không tải được giỏ hàng');
    }
  }

  Future<void> capNhatSoLuong(int machitiethd, int soluong) async {
    try {
      await _dio.put(
        '/api/giohang/$machitiethd',
        queryParameters: {'soluong': soluong},
      );
    } on DioException catch (e) {
      throw _loi(e, 'Lỗi cập nhật số lượng');
    }
  }

  Future<void> xoaMot(int machitiethd) async {
    try {
      await _dio.delete('/api/giohang/$machitiethd');
    } on DioException catch (e) {
      throw _loi(e, 'Lỗi xóa sản phẩm');
    }
  }

  Future<void> xoaTatCa(int makh) async {
    try {
      await _dio.delete('/api/giohang/xoa-tat-ca/$makh');
    } on DioException catch (e) {
      throw _loi(e, 'Lỗi xóa tất cả');
    }
  }

  Future<void> thanhToan(int makh, List<int> dsMaChiTiet) async {
    try {
      await _dio.post(
        '/api/giohang/thanhtoan',
        data: {'makh': makh, 'dsMaChiTiet': dsMaChiTiet},
      );
    } on DioException catch (e) {
      throw _loi(e, 'Thanh toán thất bại');
    }
  }

  Exception _loi(DioException e, String message) {
    final code = e.response?.statusCode;
    return Exception(code != null ? '$message ($code)' : '$message (lỗi kết nối)');
  }
}

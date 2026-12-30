import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/sp_giohang.dart';

class GioHangRepository {
  final Dio _dio = AppConfig.dio;

  Future<List<SpGioHang>> layGioHang(int makh) async {
    try {
      final data = AppConfig.unwrapData(await _dio.get('/api/giohang/$makh'));
      return (data as List<dynamic>)
          .map((e) => SpGioHang.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Không tải được giỏ hàng');
    }
  }

  Future<void> themVaoGio({
    required int makh,
    required String masach,
    int soluong = 1,
  }) async {
    try {
      AppConfig.unwrapData(
        await _dio.post(
          '/api/giohang/them',
          data: {'makh': makh, 'masach': masach, 'soluong': soluong},
        ),
      );
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Không thêm được sách vào giỏ hàng');
    }
  }

  Future<void> capNhatSoLuong(int machitiethd, int soluong) async {
    try {
      AppConfig.unwrapData(
        await _dio.put(
          '/api/giohang/$machitiethd',
          queryParameters: {'soluong': soluong},
        ),
      );
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Lỗi cập nhật số lượng');
    }
  }

  Future<void> xoaMot(int machitiethd) async {
    try {
      AppConfig.unwrapData(await _dio.delete('/api/giohang/$machitiethd'));
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Lỗi xóa sản phẩm');
    }
  }

  Future<void> xoaTatCa(int makh) async {
    try {
      AppConfig.unwrapData(
        await _dio.delete('/api/giohang/xoa-tat-ca/$makh'),
      );
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Lỗi xóa tất cả');
    }
  }

  Future<void> thanhToan(int makh, List<int> dsMaChiTiet) async {
    try {
      AppConfig.unwrapData(
        await _dio.post(
          '/api/giohang/thanhtoan',
          data: {'makh': makh, 'dsMaChiTiet': dsMaChiTiet},
        ),
      );
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Thanh toán thất bại');
    }
  }
}

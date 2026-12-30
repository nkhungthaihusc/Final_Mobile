import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../models/don_hang.dart';
import '../models/order_model.dart';

class LichSuRepository {
  final Dio _dio = AppConfig.dio;

  Future<List<DonHang>> layLichSu(int maKH) async {
    try {
      final data = AppConfig.unwrapData(await _dio.get('/api/lichsu/$maKH'));
      return (data as List<dynamic>)
          .map((e) => DonHang.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Không tải được lịch sử mua hàng');
    }
  }

  Future<OrderSummaryModel?> layDonMoiNhat(int maKH) async {
    try {
      final data = AppConfig.unwrapData(
        await _dio.get('/api/lichsu/$maKH/moi-nhat'),
      );
      if (data == null) return null;
      return OrderSummaryModel.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AppConfig.parseError(e, 'Không tải được đơn hàng mới nhất');
    }
  }
}

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/sp_giohang.dart';

class GioHangApi {
  static String get baseUrl {
    const envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) return envUrl;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8080';
    }
    return 'http://localhost:8080';
  }

  Future<List<SpGioHang>> layGioHang(int makh) async {
    final res = await http.get(Uri.parse('$baseUrl/api/giohang/$makh'));
    if (res.statusCode != 200) {
      throw Exception('Không tải được giỏ hàng (${res.statusCode})');
    }
    final List<dynamic> data = jsonDecode(res.body) as List<dynamic>;
    return data
        .map((e) => SpGioHang.fromJson(e as Map<String, dynamic>, baseUrl))
        .toList();
  }

  Future<void> capNhatSoLuong(int machitiethd, int soluong) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/giohang/$machitiethd?soluong=$soluong'),
    );
    if (res.statusCode != 200) {
      throw Exception('Lỗi cập nhật số lượng (${res.statusCode})');
    }
  }

  Future<void> xoaMot(int machitiethd) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/giohang/$machitiethd'),
    );
    if (res.statusCode != 200) {
      throw Exception('Lỗi xóa sản phẩm (${res.statusCode})');
    }
  }

  Future<void> xoaTatCa(int makh) async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/giohang/xoa-tat-ca/$makh'),
    );
    if (res.statusCode != 200) {
      throw Exception('Lỗi xóa tất cả (${res.statusCode})');
    }
  }

  Future<void> thanhToan(int makh, List<int> dsMaChiTiet) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/giohang/thanhtoan'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'makh': makh, 'dsMaChiTiet': dsMaChiTiet}),
    );
    if (res.statusCode != 200) {
      throw Exception('Thanh toán thất bại (${res.statusCode})');
    }
  }
}

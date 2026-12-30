import 'package:flutter/material.dart';

class DonHang {
  final String maDon;
  final String tenSach;
  final int soLuong;
  final int gia;
  final bool daThanhToan;
  final Color mauBia;

  const DonHang({
    required this.maDon,
    required this.tenSach,
    required this.soLuong,
    required this.gia,
    required this.daThanhToan,
    required this.mauBia,
  });
}

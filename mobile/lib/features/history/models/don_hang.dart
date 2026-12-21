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

List<DonHang> duLieuMauDonHang() {
  return const [
    DonHang(
      maDon: '#GS-89641',
      tenSach: 'Mắt biếc',
      soLuong: 1,
      gia: 110000,
      daThanhToan: true,
      mauBia: Color(0xFF2B6E7D),
    ),
    DonHang(
      maDon: '#GS-88420',
      tenSach: 'Nhà giả kim',
      soLuong: 1,
      gia: 104000,
      daThanhToan: true,
      mauBia: Color(0xFFE7BA73),
    ),
    DonHang(
      maDon: '#GS-87216',
      tenSach: 'Dế Mèn phiêu lưu ký',
      soLuong: 1,
      gia: 65000,
      daThanhToan: false,
      mauBia: Color(0xFF8FB970),
    ),
  ];
}

String formatTienVnd(int soTien) {
  final str = soTien.toString();
  final buffer = StringBuffer();
  for (int i = 0; i < str.length; i++) {
    if (i > 0 && (str.length - i) % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(str[i]);
  }
  return '$buffer đ';
}

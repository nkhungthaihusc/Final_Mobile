import 'package:flutter/material.dart';

import '../config/app_config.dart';

class DonHang {
  final int maHoaDon;
  final String maDon;
  final String tenSach;
  final int soLuong;
  final int gia;
  final bool daThanhToan;
  final Color mauBia;
  final String? anhUrl;
  final DateTime? ngayMua;

  const DonHang({
    this.maHoaDon = 0,
    required this.maDon,
    required this.tenSach,
    required this.soLuong,
    required this.gia,
    required this.daThanhToan,
    required this.mauBia,
    this.anhUrl,
    this.ngayMua,
  });

  static const _coverColors = [
    Color(0xFF2D6A7B),
    Color(0xFF7B3F2D),
    Color(0xFF3A5A40),
    Color(0xFF4A4E69),
  ];

  factory DonHang.fromJson(Map<String, dynamic> json) {
    final maHoaDon = (json['maHoaDon'] as num?)?.toInt() ?? 0;
    final maHoaDonText = maHoaDon.toString();
    final url = AppConfig.resolveImageUrl(json['anh']?.toString());
    final rawDate = json['ngayMua']?.toString();
    return DonHang(
      maHoaDon: maHoaDon,
      maDon: 'HD$maHoaDonText',
      tenSach: (json['tenSach'] ?? '').toString(),
      soLuong: (json['soLuongMua'] as num?)?.toInt() ?? 0,
      gia: (json['gia'] as num?)?.toInt() ?? 0,
      daThanhToan: json['daMua'] == true,
      mauBia: _coverColors[maHoaDonText.hashCode.abs() % _coverColors.length],
      anhUrl: url.isEmpty ? null : url,
      ngayMua: rawDate == null ? null : DateTime.tryParse(rawDate),
    );
  }
}

/// Một hóa đơn đã gom các dòng sách và sắp xếp mới nhất lên đầu.
class HoaDonLichSu {
  const HoaDonLichSu({
    required this.maHoaDon,
    required this.maDon,
    required this.items,
    required this.daThanhToan,
    this.ngayMua,
  });

  final int maHoaDon;
  final String maDon;
  final List<DonHang> items;
  final bool daThanhToan;
  final DateTime? ngayMua;

  int get tongSoLuong => items.fold(0, (sum, item) => sum + item.soLuong);
  int get tongTien => items.fold(0, (sum, item) => sum + item.gia);
}

List<HoaDonLichSu> groupOrdersByInvoice(List<DonHang> rawItems) {
  final grouped = <String, List<DonHang>>{};
  for (final item in rawItems) {
    grouped.putIfAbsent(item.maDon, () => []).add(item);
  }

  final invoices = grouped.entries.map((entry) {
    final items = entry.value;
    final first = items.first;
    DateTime? latestDate;
    for (final item in items) {
      final d = item.ngayMua;
      if (d != null && (latestDate == null || d.isAfter(latestDate))) {
        latestDate = d;
      }
    }
    return HoaDonLichSu(
      maHoaDon: first.maHoaDon,
      maDon: entry.key,
      items: items,
      daThanhToan: items.every((e) => e.daThanhToan),
      ngayMua: latestDate,
    );
  }).toList();

  invoices.sort((a, b) {
    if (a.ngayMua != null && b.ngayMua != null) {
      final dateCmp = b.ngayMua!.compareTo(a.ngayMua!);
      if (dateCmp != 0) return dateCmp;
    } else if (a.ngayMua != null || b.ngayMua != null) {
      return b.ngayMua != null ? 1 : -1;
    }
    return b.maHoaDon.compareTo(a.maHoaDon);
  });

  return invoices;
}

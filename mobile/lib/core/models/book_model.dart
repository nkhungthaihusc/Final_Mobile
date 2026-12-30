import 'package:flutter/material.dart';

import '../config/app_config.dart';

/// Danh mục sách hiển thị trên Trang chủ.
class BookCategory {
  const BookCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });

  static const _styles = [
    (Icons.menu_book_rounded, Color(0xFF2B6CB0), Color(0xFFEBF4FF)),
    (Icons.computer_rounded, Color(0xFF0F766E), Color(0xFFE6FFFA)),
    (Icons.auto_stories_rounded, Color(0xFFC05621), Color(0xFFFFF5EB)),
    (Icons.science_rounded, Color(0xFF6B46C1), Color(0xFFF3E8FF)),
    (Icons.trending_up_rounded, Color(0xFF2F855A), Color(0xFFE6F4EA)),
    (Icons.psychology_rounded, Color(0xFFB7791F), Color(0xFFFFFAF0)),
  ];

  static (IconData, Color, Color) _pickStyle(String id, String label) {
    final key = '$id $label'.toLowerCase();
    if (key.contains('tin') || key.contains('cong nghe')) return _styles[1];
    if (key.contains('van')) return _styles[2];
    if (key.contains('hoa') || key.contains('khoa') || key.contains('vat ly') || key.contains('y hoc')) {
      return _styles[3];
    }
    if (key.contains('kinh') || key.contains('chinh')) return _styles[4];
    if (key.contains('tam ly') || key.contains('bi quyet')) return _styles[5];
    if (key.contains('toan') || key.contains('dia') || key.contains('lich') || key.contains('ngoai') || key.contains('on thi')) {
      return _styles[0];
    }
    return _styles[id.hashCode.abs() % _styles.length];
  }

  factory BookCategory.fromJson(Map<String, dynamic> json) {
    final id = (json['maLoai'] ?? '').toString();
    final label = (json['tenLoai'] ?? id).toString();
    final style = _pickStyle(id, label);
    return BookCategory(
      id: id,
      label: label,
      icon: style.$1,
      iconColor: style.$2,
      bgColor: style.$3,
    );
  }

  final String id;
  final String label;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
}

/// Thông tin một cuốn sách.
class BookModel {
  const BookModel({
    required this.id,
    required this.title,
    required this.author,
    required this.price,
    required this.categoryId,
    this.coverUrl,
    this.stock,
    this.volume,
    this.createdAt,
    this.coverColors = const [Color(0xFF2D6A7B), Color(0xFF163B4D)],
  });

  static const _coverPalettes = [
    [Color(0xFF2D6A7B), Color(0xFF163B4D)],
    [Color(0xFF7B3F2D), Color(0xFF4A2016)],
    [Color(0xFF3A5A40), Color(0xFF1E3222)],
    [Color(0xFF4A4E69), Color(0xFF22223B)],
  ];

  factory BookModel.fromJson(Map<String, dynamic> json) {
    final id = (json['maSach'] ?? '').toString();
    final url = AppConfig.resolveImageUrl(json['anh']?.toString());
    final rawDate = json['ngayNhap']?.toString();
    return BookModel(
      id: id,
      title: (json['tenSach'] ?? '').toString(),
      author: (json['tacGia'] ?? '').toString(),
      price: (json['gia'] as num?)?.toInt() ?? 0,
      categoryId: (json['maLoai'] ?? '').toString(),
      coverUrl: url.isEmpty ? null : url,
      stock: (json['soLuong'] as num?)?.toInt(),
      volume: json['soTap']?.toString().trim(),
      createdAt: rawDate == null ? null : DateTime.tryParse(rawDate),
      coverColors: _coverPalettes[id.hashCode.abs() % _coverPalettes.length],
    );
  }

  final String id;
  final String title;
  final String author;
  final int price;
  final String categoryId;
  final String? coverUrl;
  final int? stock;
  final String? volume;
  final DateTime? createdAt;
  final List<Color> coverColors;

  String get formattedPrice => formatVnd(price);
}

/// Định dạng số tiền kiểu Việt Nam (ví dụ: 214000 -> "214.000 đ").
String formatVnd(int amount) {
  final isNegative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromRight = digits.length - i;
    buffer.write(digits[i]);
    if (fromRight > 1 && fromRight % 3 == 1) {
      buffer.write('.');
    }
  }
  return '${isNegative ? '-' : ''}$buffer đ';
}

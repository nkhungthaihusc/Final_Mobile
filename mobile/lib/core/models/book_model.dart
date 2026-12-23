import 'package:flutter/material.dart';

/// Danh mục sách hiển thị trên Trang chủ.
class BookCategory {
  const BookCategory({
    required this.id,
    required this.label,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });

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
    this.coverColors = const [Color(0xFF2D6A7B), Color(0xFF163B4D)],
  });

  final String id;
  final String title;
  final String author;
  final int price;
  final String categoryId;
  final String? coverUrl;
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

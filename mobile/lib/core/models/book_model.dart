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

  /// Dữ liệu mẫu tạm thời; thay bằng API/Repository khi kết nối backend.
  static const List<BookCategory> samples = [
    BookCategory(
      id: 'van-hoc',
      label: 'Văn học',
      icon: Icons.menu_book_rounded,
      iconColor: Color(0xFF2F6DB5),
      bgColor: Color(0xFFEAF2FC),
    ),
    BookCategory(
      id: 'kinh-te',
      label: 'Kinh tế',
      icon: Icons.trending_up_rounded,
      iconColor: Color(0xFFEB8A00),
      bgColor: Color(0xFFFFF3E0),
    ),
    BookCategory(
      id: 'ky-nang',
      label: 'Kỹ năng',
      icon: Icons.psychology_rounded,
      iconColor: Color(0xFFD9648B),
      bgColor: Color(0xFFFCEBF1),
    ),
    BookCategory(
      id: 'thieu-nhi',
      label: 'Thiếu nhi',
      icon: Icons.rocket_launch_rounded,
      iconColor: Color(0xFFE65100),
      bgColor: Color(0xFFFFEDE5),
    ),
  ];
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

  /// Dữ liệu mẫu tạm thời; thay bằng dữ liệu từ API sau này.
  static const List<BookModel> samples = [
    BookModel(
      id: 'b1',
      title: 'Mắt biếc',
      author: 'Nguyễn Nhật Ánh',
      price: 110000,
      categoryId: 'van-hoc',
      coverColors: [Color(0xFF2E6F7E), Color(0xFF83B2A8)],
    ),
    BookModel(
      id: 'b2',
      title: 'Nhà giả kim',
      author: 'Paulo Coelho',
      price: 104000,
      categoryId: 'van-hoc',
      coverColors: [Color(0xFFE8A94B), Color(0xFFF4D08B)],
    ),
    BookModel(
      id: 'b3',
      title: 'Dế Mèn phiêu lưu ký',
      author: 'Tô Hoài',
      price: 65000,
      categoryId: 'thieu-nhi',
      coverColors: [Color(0xFF4B8B59), Color(0xFFA7CF8C)],
    ),
    BookModel(
      id: 'b4',
      title: 'Tư duy nhanh và chậm',
      author: 'Daniel Kahneman',
      price: 185000,
      categoryId: 'ky-nang',
      coverColors: [Color(0xFF3F51B5), Color(0xFF7986CB)],
    ),
  ];
}

/// Định dạng số tiền kiểu Việt Nam (ví dụ: 214000 -> "214.000 đ").
String formatVnd(int amount) {
  final digits = amount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final fromRight = digits.length - i;
    buffer.write(digits[i]);
    if (fromRight > 1 && fromRight % 3 == 1) {
      buffer.write('.');
    }
  }
  return '$buffer đ';
}

import 'package:flutter/material.dart';

/// Hiển thị ảnh bìa sách từ asset local hoặc URL mạng, kèm widget dự phòng khi lỗi.
class BookCoverImage extends StatelessWidget {
  const BookCoverImage({
    super.key,
    required this.source,
    required this.placeholder,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });

  final String? source;
  final Widget placeholder;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final path = (source ?? '').trim();
    if (path.isEmpty) return placeholder;

    if (path.startsWith('http://') || path.startsWith('https://')) {
      return Image.network(
        path,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => placeholder,
      );
    }
    return Image.asset(
      path,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}

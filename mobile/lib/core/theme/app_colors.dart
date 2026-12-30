import 'package:flutter/material.dart';

/// Bảng màu dùng chung cho ứng dụng Góc Sách.
class AppColors {
  const AppColors._();

  static const Color primary = Color(0xFFEE6A0B);
  static const Color headerTop = Color(0xFFF9B56E);
  static const Color headerBottom = Color(0xFFF18E3C);

  static const Color background = Color(0xFFFAFAFA);
  static const Color surface = Colors.white;
  static const Color fieldSurface = Color(0xFFF2F2F3);
  static const Color border = Color(0xFFE8E8E8);
  static const Color divider = Color(0xFFE4E4E6);

  static const Color textPrimary = Color(0xFF161616);
  static const Color textSecondary = Color(0xFF6B6B6B);
  static const Color textMuted = Color(0xFF9E9E9E);

  static const Color darkBadge = Color(0xFF1E1B18);
  static const Color successBg = Color(0xFFE6F4EA);
  static const Color successText = Color(0xFF2E7D32);
  static const Color danger = Color(0xFFC62828);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [headerTop, headerBottom],
  );
}

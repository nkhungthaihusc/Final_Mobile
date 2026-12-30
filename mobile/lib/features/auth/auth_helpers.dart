import 'package:flutter/material.dart';

/// Màu sắc dùng chung cho các màn hình xác thực.
class AuthColors {
  const AuthColors._();

  static const orange = Color(0xFFEF7900);
  static const orangeLight = Color(0xFFFFC078);
  static const background = Color(0xFFFFF7EF);
  static const input = Color(0xFFF2F2F3);
  static const text = Color(0xFF171717);
  static const secondaryText = Color(0xFF777777);
}

String? validateAuthName(String? value) {
  final name = value?.trim() ?? '';
  if (name.isEmpty) return 'Vui lòng nhập họ tên';
  if (name.length < 2) return 'Họ tên quá ngắn';
  return null;
}

String? validateAuthAddress(String? value) {
  if ((value?.trim() ?? '').isEmpty) return 'Vui lòng nhập địa chỉ';
  return null;
}

String? validateAuthEmail(String? value) {
  final email = value?.trim() ?? '';
  if (email.isEmpty) return 'Vui lòng nhập email';
  if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
    return 'Email không đúng định dạng';
  }
  return null;
}

String? validateAuthPhone(String? value) {
  final phone = value?.trim() ?? '';
  if (phone.isEmpty) return 'Vui lòng nhập số điện thoại';
  if (!RegExp(r'^\+?[0-9\s().-]+$').hasMatch(phone)) {
    return 'Số điện thoại chứa ký tự không hợp lệ';
  }
  final digits = phone.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 9 || digits.length > 15) {
    return 'Số điện thoại phải có từ 9 đến 15 chữ số';
  }
  return null;
}

String? validateAuthUsername(String? value) {
  final username = value?.trim() ?? '';
  if (username.isEmpty) return 'Vui lòng nhập tên đăng nhập';
  if (username.length < 3) return 'Tên đăng nhập phải có ít nhất 3 ký tự';
  if (username.length > 30) return 'Tên đăng nhập không được quá 30 ký tự';
  return null;
}

String? validateAuthPassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Vui lòng nhập mật khẩu';
  if (password.length < 8) return 'Mật khẩu phải có ít nhất 8 ký tự';
  return null;
}

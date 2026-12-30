/// Thông tin tài khoản khách hàng dùng chung giữa Trang chủ và Tài khoản.
class UserModel {
  const UserModel({
    required this.customerCode,
    required this.fullName,
    required this.username,
    required this.email,
    required this.phone,
    required this.address,
    this.avatarUrl,
  });

  final String customerCode;
  final String fullName;
  final String username;
  final String email;
  final String phone;
  final String address;
  final String? avatarUrl;

  /// Lấy tên ngắn để chào ở Trang chủ (ví dụ: "Nguyễn Minh Anh" -> "Minh Anh").
  String get greetingName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length <= 2) return fullName;
    return parts.sublist(parts.length - 2).join(' ');
  }

  /// Ẩn một phần số điện thoại giống màn hình Tài khoản (ví dụ: "09•• ••• 678").
  String get maskedPhone {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 6) return phone;
    final prefix = digits.substring(0, 2);
    final suffix = digits.substring(digits.length - 3);
    return '$prefix•• ••• $suffix';
  }
}

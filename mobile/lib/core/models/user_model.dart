/// Thông tin tài khoản khách hàng dùng chung giữa Trang chủ và Tài khoản.
class KhachHang {
  const KhachHang({
    required this.makh,
    required this.hoten,
    required this.diachi,
    required this.sodt,
    required this.email,
    required this.tendn,
  });

  factory KhachHang.fromJson(Map<String, dynamic> json) {
    return KhachHang(
      makh: (json['makh'] as num).toInt(),
      hoten: (json['hoten'] ?? '').toString(),
      diachi: (json['diachi'] ?? '').toString(),
      sodt: (json['sodt'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      tendn: (json['tendn'] ?? '').toString(),
    );
  }

  final int makh;
  final String hoten;
  final String diachi;
  final String sodt;
  final String email;
  final String tendn;
}

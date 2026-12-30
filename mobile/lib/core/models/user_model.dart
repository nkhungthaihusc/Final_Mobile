/// Thông tin tài khoản khách hàng dùng chung giữa Trang chủ và Tài khoản.
class KhachHang {
  const KhachHang({
    required this.makh,
    required this.hoten,
    required this.diachi,
    required this.sodt,
    required this.email,
    required this.tendn,
    required this.pass,
  });

  final String makh;
  final String hoten;
  final String diachi;
  final String sodt;
  final String email;
  final String tendn;
  final String pass;
}

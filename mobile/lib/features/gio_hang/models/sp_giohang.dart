class SpGioHang {
  SpGioHang({
    required this.id,
    required this.tensach,
    required this.tacgia,
    required this.gia,
    required this.hinhanh,
    this.soluong = 1,
    this.dachon = true,
  });

  final String id;
  final String tensach;
  final String tacgia;
  final int gia;
  final String hinhanh;
  int soluong;
  bool dachon;

  int get thanhtien => gia * soluong;
}

String dinhdangTien(int sotien) {
  final am = sotien < 0;
  final chuoi = sotien.abs().toString();
  final buffer = StringBuffer();

  for (var i = 0; i < chuoi.length; i++) {
    final vitri = chuoi.length - i;
    buffer.write(chuoi[i]);
    if (vitri > 1 && vitri % 3 == 1) {
      buffer.write('.');
    }
  }

  return '${am ? '-' : ''}$buffer đ';
}

List<SpGioHang> dulieuMauGioHang() => [
  SpGioHang(
    id: 'sach-1',
    tensach: 'Mắt biếc',
    tacgia: 'Nguyễn Nhật Ánh',
    gia: 110000,
    hinhanh: '',
  ),
  SpGioHang(
    id: 'sach-2',
    tensach: 'Nhà giả kim',
    tacgia: 'Paulo Coelho',
    gia: 104000,
    hinhanh: '',
  ),
];

class SpGioHang {
  SpGioHang({
    this.machitiethd,
    required this.id,
    required this.tensach,
    required this.tacgia,
    required this.gia,
    required this.hinhanh,
    this.soluong = 1,
    this.dachon = true,
  });

  factory SpGioHang.fromJson(Map<String, dynamic> json, String baseUrl) {
    final anhRaw = (json['hinhanh'] ?? '').toString().trim();
    final anhUrl = anhRaw.isEmpty
        ? ''
        : (anhRaw.startsWith('http') ? anhRaw : '$baseUrl/$anhRaw');

    return SpGioHang(
      machitiethd: (json['machitiethd'] as num?)?.toInt(),
      id: (json['masach'] ?? '').toString(),
      tensach: (json['tensach'] ?? '').toString(),
      tacgia: (json['tacgia'] ?? '').toString(),
      gia: (json['gia'] as num?)?.toInt() ?? 0,
      hinhanh: anhUrl,
      soluong: (json['soluong'] as num?)?.toInt() ?? 1,
    );
  }

  final int? machitiethd;
  final String id;
  final String tensach;
  final String tacgia;
  final int gia;
  final String hinhanh;
  int soluong;
  bool dachon;

  int get thanhtien => gia * soluong;
}

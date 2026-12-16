import 'package:flutter/material.dart';

import 'models/sp_giohang.dart';
import 'widgets/header_giohang.dart';
import 'widgets/the_sp.dart';

class GioHangPage extends StatefulWidget {
  const GioHangPage({super.key});

  @override
  State<GioHangPage> createState() => _GioHangPageState();
}

class _GioHangPageState extends State<GioHangPage> {
  final List<SpGioHang> _danhsach = dulieuMauGioHang();

  int get _tongtien => _danhsach
      .where((sp) => sp.dachon)
      .fold(0, (tong, sp) => tong + sp.thanhtien);
  int get _tongsoluong => _danhsach
      .where((sp) => sp.dachon)
      .fold(0, (tong, sp) => tong + sp.soluong);

  bool get _chontatca =>
      _danhsach.isNotEmpty && _danhsach.every((sp) => sp.dachon);
  void _chonTatCa(bool giaTri) {
    setState(() {
      for (final sp in _danhsach) {
        sp.dachon = giaTri;
      }
    });
  }

  void _giamSoLuong(SpGioHang sp) {
    if (sp.soluong > 1) {
      setState(() => sp.soluong--);
    }
  }

  Future<void> _xacNhanXoa({
    required String tieude,
    required String noidung,
    required VoidCallback khiDongY,
  }) async {
    final dongy = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(tieude),
        content: Text(noidung),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (dongy == true) {
      setState(khiDongY);
    }
  }

  void _xoaTatCa() {
    if (_danhsach.isEmpty) return;
    _xacNhanXoa(
      tieude: 'Xóa tất cả',
      noidung: 'Bạn muốn xóa toàn bộ sách khỏi giỏ hàng?',
      khiDongY: () => _danhsach.clear(),
    );
  }

  void _xoaDaChon() {
    if (!_danhsach.any((sp) => sp.dachon)) return;
    _xacNhanXoa(
      tieude: 'Xóa mục đã chọn',
      noidung: 'Bạn muốn xóa các sách đang chọn khỏi giỏ hàng?',
      khiDongY: () => _danhsach.removeWhere((sp) => sp.dachon),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          HeaderGioHang(
            tongtien: _tongtien,
            tongsoluong: _tongsoluong,
            chontatca: _chontatca,
            onChonTatCa: _chonTatCa,
            onXoaTatCa: _xoaTatCa,
          ),
          const SizedBox(height: 32),
          Expanded(
            child: _danhsach.isEmpty
                ? const Center(child: Text('Giỏ hàng đang trống'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _danhsach.length,
                    itemBuilder: (context, index) {
                      final sp = _danhsach[index];
                      return TheSp(
                        sp: sp,
                        onChon: (v) => setState(() => sp.dachon = v),
                        onTang: () => setState(() => sp.soluong++),
                        onGiam: () => _giamSoLuong(sp),
                        onXoa: () => setState(() => _danhsach.removeAt(index)),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _danhsach.any((sp) => sp.dachon)
                          ? _xoaDaChon
                          : null,
                      icon: const Icon(Icons.delete_outline, size: 20),
                      label: const Text('Xóa mục đã chọn'),
                    ),
                  ),
                  const Divider(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Tổng cộng', style: TextStyle(fontSize: 16)),
                      Text(
                        dinhdangTien(_tongtien),
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _tongsoluong > 0
                          ? () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Đặt hàng thành công: ${dinhdangTien(_tongtien)}',
                                  ),
                                ),
                              );
                            }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8630A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: const Text(
                        'Thanh toán',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

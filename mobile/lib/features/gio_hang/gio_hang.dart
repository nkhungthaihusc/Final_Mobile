import 'package:flutter/material.dart';

import 'models/sp_giohang.dart';
import 'services/giohang_api.dart';
import 'widgets/header_giohang.dart';
import 'widgets/the_sp.dart';

class GioHangPage extends StatefulWidget {
  const GioHangPage({
    super.key,
    this.makh = 22,
    this.dulieuBanDau,
  });

  final int makh;
  final List<SpGioHang>? dulieuBanDau;

  @override
  State<GioHangPage> createState() => _GioHangPageState();
}

class _GioHangPageState extends State<GioHangPage> {
  final GioHangApi _api = GioHangApi();
  List<SpGioHang> _danhsach = [];
  bool _dangTai = true;
  bool _dangXuLy = false;
  String? _loi;

  @override
  void initState() {
    super.initState();
    if (widget.dulieuBanDau != null) {
      _danhsach = List<SpGioHang>.from(widget.dulieuBanDau!);
      _dangTai = false;
    } else {
      _taiGioHang();
    }
  }

  Future<void> _taiGioHang() async {
    setState(() {
      _dangTai = true;
      _loi = null;
    });
    try {
      final data = await _api.layGioHang(widget.makh);
      if (!mounted) return;
      setState(() {
        _danhsach = data;
        _dangTai = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loi = e.toString().replaceFirst('Exception: ', '');
        _dangTai = false;
      });
    }
  }

  void _baoLoi(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
    );
  }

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

  Future<void> _tangSoLuong(SpGioHang sp) async {
    final slMoi = sp.soluong + 1;
    setState(() => sp.soluong = slMoi);
    if (sp.machitiethd == null) return;
    try {
      await _api.capNhatSoLuong(sp.machitiethd!, slMoi);
    } catch (e) {
      if (!mounted) return;
      setState(() => sp.soluong = slMoi - 1);
      _baoLoi(e);
    }
  }

  Future<void> _giamSoLuong(SpGioHang sp) async {
    if (sp.soluong <= 1) return;
    final slMoi = sp.soluong - 1;
    setState(() => sp.soluong = slMoi);
    if (sp.machitiethd == null) return;
    try {
      await _api.capNhatSoLuong(sp.machitiethd!, slMoi);
    } catch (e) {
      if (!mounted) return;
      setState(() => sp.soluong = slMoi + 1);
      _baoLoi(e);
    }
  }

  Future<void> _xoaMot(int index) async {
    final sp = _danhsach[index];
    setState(() => _danhsach.removeAt(index));
    if (sp.machitiethd == null) return;
    try {
      await _api.xoaMot(sp.machitiethd!);
    } catch (e) {
      if (!mounted) return;
      setState(() => _danhsach.insert(index, sp));
      _baoLoi(e);
    }
  }

  Future<void> _xacNhanXoa({
    required String tieude,
    required String noidung,
    required Future<void> Function() khiDongY,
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
      await khiDongY();
    }
  }

  void _xoaTatCa() {
    if (_danhsach.isEmpty) return;
    _xacNhanXoa(
      tieude: 'Xóa tất cả',
      noidung: 'Bạn muốn xóa toàn bộ sách khỏi giỏ hàng?',
      khiDongY: () async {
        final coApi = _danhsach.any((sp) => sp.machitiethd != null);
        try {
          if (coApi) await _api.xoaTatCa(widget.makh);
          if (!mounted) return;
          setState(() => _danhsach.clear());
        } catch (e) {
          _baoLoi(e);
        }
      },
    );
  }

  void _xoaDaChon() {
    if (!_danhsach.any((sp) => sp.dachon)) return;
    _xacNhanXoa(
      tieude: 'Xóa mục đã chọn',
      noidung: 'Bạn muốn xóa các sách đang chọn khỏi giỏ hàng?',
      khiDongY: () async {
        final canXoa = _danhsach.where((sp) => sp.dachon).toList();
        try {
          for (final sp in canXoa) {
            if (sp.machitiethd != null) {
              await _api.xoaMot(sp.machitiethd!);
            }
          }
          if (!mounted) return;
          setState(() => _danhsach.removeWhere((sp) => sp.dachon));
        } catch (e) {
          _baoLoi(e);
          await _taiGioHang();
        }
      },
    );
  }

  Future<void> _thanhToan() async {
    final dsChon = _danhsach.where((sp) => sp.dachon).toList();
    if (dsChon.isEmpty || _dangXuLy) return;

    final tongThanhToan = _tongtien;
    final dsMaChiTiet = dsChon
        .where((sp) => sp.machitiethd != null)
        .map((sp) => sp.machitiethd!)
        .toList();

    setState(() => _dangXuLy = true);
    try {
      if (dsMaChiTiet.isNotEmpty) {
        await _api.thanhToan(widget.makh, dsMaChiTiet);
      }
      if (!mounted) return;
      setState(() {
        _danhsach.removeWhere((sp) => sp.dachon);
        _dangXuLy = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Đặt hàng thành công: ${dinhdangTien(tongThanhToan)}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _dangXuLy = false);
      _baoLoi(e);
    }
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
          Expanded(child: _noiDungDanhSach()),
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
                      onPressed: (_tongsoluong > 0 && !_dangXuLy)
                          ? _thanhToan
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE8630A),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: _dangXuLy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : const Text(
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

  Widget _noiDungDanhSach() {
    if (_dangTai) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_loi != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loi!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _taiGioHang,
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }
    if (_danhsach.isEmpty) {
      return RefreshIndicator(
        onRefresh: _taiGioHang,
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(child: Text('Giỏ hàng đang trống')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _taiGioHang,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _danhsach.length,
        itemBuilder: (context, index) {
          final sp = _danhsach[index];
          return TheSp(
            sp: sp,
            onChon: (v) => setState(() => sp.dachon = v),
            onTang: () => _tangSoLuong(sp),
            onGiam: () => _giamSoLuong(sp),
            onXoa: () => _xoaMot(index),
          );
        },
      ),
    );
  }
}

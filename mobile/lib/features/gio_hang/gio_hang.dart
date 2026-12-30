import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/book_model.dart';
import '../../core/models/sp_giohang.dart';
import '../../core/providers/gio_hang_provider.dart';
import '../../core/theme/app_colors.dart';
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
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<GioHangProvider>();
      if (widget.dulieuBanDau != null) {
        provider.khoiTaoDuLieu(widget.dulieuBanDau!);
      } else {
        provider.taiGioHang(widget.makh);
      }
    });
  }

  void _baoLoi(String? message) {
    if (!mounted || message == null || message.isEmpty) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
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

  void _xoaTatCa(GioHangProvider provider) {
    if (provider.danhSach.isEmpty) return;
    _xacNhanXoa(
      tieude: 'Xóa tất cả',
      noidung: 'Bạn muốn xóa toàn bộ sách khỏi giỏ hàng?',
      khiDongY: () async {
        final loi = await provider.xoaTatCa(widget.makh);
        _baoLoi(loi);
      },
    );
  }

  void _xoaDaChon(GioHangProvider provider) {
    if (!provider.coMucDaChon) return;
    _xacNhanXoa(
      tieude: 'Xóa mục đã chọn',
      noidung: 'Bạn muốn xóa các sách đang chọn khỏi giỏ hàng?',
      khiDongY: () async {
        final loi = await provider.xoaDaChon(widget.makh);
        _baoLoi(loi);
      },
    );
  }

  Future<void> _thanhToan(GioHangProvider provider) async {
    if (provider.tongSoLuong == 0 || provider.dangXuLy) return;
    final tongThanhToan = provider.tongTien;
    final loi = await provider.thanhToan(widget.makh);
    if (!mounted) return;
    if (loi != null) {
      _baoLoi(loi);
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Đặt hàng thành công: ${formatVnd(tongThanhToan)}'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<GioHangProvider>();

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Column(
        children: [
          HeaderGioHang(
            tongtien: provider.tongTien,
            tongsoluong: provider.tongSoLuong,
            chontatca: provider.chonTatCa,
            onChonTatCa: provider.doiChonTatCa,
            onXoaTatCa: () => _xoaTatCa(provider),
          ),
          const SizedBox(height: 32),
          Expanded(child: _noiDungDanhSach(provider)),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: provider.coMucDaChon
                          ? () => _xoaDaChon(provider)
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
                        formatVnd(provider.tongTien),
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
                      onPressed: (provider.tongSoLuong > 0 && !provider.dangXuLy)
                          ? () => _thanhToan(provider)
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(28),
                        ),
                      ),
                      child: provider.dangXuLy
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

  Widget _noiDungDanhSach(GioHangProvider provider) {
    if (provider.dangTai) {
      return const Center(child: CircularProgressIndicator());
    }
    if (provider.loi != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.loi!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => provider.taiGioHang(widget.makh),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }
    if (provider.danhSach.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.taiGioHang(widget.makh),
        child: ListView(
          children: const [
            SizedBox(height: 120),
            Center(child: Text('Giỏ hàng đang trống')),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () => provider.taiGioHang(widget.makh),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: provider.danhSach.length,
        itemBuilder: (context, index) {
          final sp = provider.danhSach[index];
          return TheSp(
            sp: sp,
            onChon: (v) => provider.chonSanPham(sp, v),
            onTang: () async => _baoLoi(await provider.tangSoLuong(sp)),
            onGiam: () async => _baoLoi(await provider.giamSoLuong(sp)),
            onXoa: () async => _baoLoi(await provider.xoaMot(index)),
          );
        },
      ),
    );
  }
}

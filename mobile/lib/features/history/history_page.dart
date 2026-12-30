import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/models/don_hang.dart';
import '../../core/providers/auth_provider.dart';
import '../../core/providers/lich_su_provider.dart';
import '../../core/theme/app_colors.dart';
import '../auth/login_page.dart';
import 'chi_tiet_hoa_don_page.dart';
import 'widgets/header_lich_su.dart';
import 'widgets/the_don_hang.dart';

class LichSuMuaHangPage extends StatefulWidget {
  const LichSuMuaHangPage({
    super.key,
    this.orders,
    this.tenKhachHang = '',
    this.maKhachHang = '',
    this.onLoginTap,
  });

  final List<DonHang>? orders;
  final String tenKhachHang;
  final String maKhachHang;
  final VoidCallback? onLoginTap;

  @override
  State<LichSuMuaHangPage> createState() => _LichSuMuaHangPageState();
}

class _LichSuMuaHangPageState extends State<LichSuMuaHangPage> {
  final TextEditingController _searchController = TextEditingController();
  String _tuKhoa = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openLogin() {
    if (widget.onLoginTap != null) {
      widget.onLoginTap!();
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final useExternalOrders = widget.orders != null;
    final user = useExternalOrders ? null : context.watch<AuthProvider>().user;
    final provider = useExternalOrders ? null : context.watch<LichSuProvider>();

    final sourceOrders = widget.orders ?? provider?.danhSach ?? const [];
    final q = _tuKhoa.trim().toLowerCase();
    final danhSachHoaDon = groupOrdersByInvoice(sourceOrders).where((hoaDon) {
      if (q.isEmpty) return true;
      return hoaDon.maDon.toLowerCase().contains(q) ||
          hoaDon.items.any((s) => s.tenSach.toLowerCase().contains(q));
    }).toList();

    if (!useExternalOrders && user == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 16,
                20,
                22,
              ),
              decoration: const BoxDecoration(
                gradient: AppColors.headerGradient,
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
              ),
              child: const Text(
                'Lịch sử mua hàng',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Vui lòng đăng nhập để xem lịch sử mua hàng',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: _openLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Đăng nhập'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    final tenKh = widget.tenKhachHang.isNotEmpty
        ? widget.tenKhachHang
        : (user?.hoten ?? 'Khách hàng');
    final maKh = widget.maKhachHang.isNotEmpty
        ? widget.maKhachHang
        : (user != null ? user.makh.toString() : '--');

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          HeaderLichSu(
            tenKhachHang: tenKh,
            maKhachHang: maKh,
            searchController: _searchController,
            onSearchChanged: (value) => setState(() => _tuKhoa = value),
          ),
          const SizedBox(height: 36),
          Expanded(
            child: _buildBody(
              maKH: user?.makh,
              provider: provider,
              danhSachHoaDon: danhSachHoaDon,
            ),
          ),
        ],
      ),
    );
  }

  void _openInvoiceDetail(HoaDonLichSu hoaDon) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChiTietHoaDonPage(hoaDon: hoaDon),
      ),
    );
  }

  Widget _buildBody({
    required int? maKH,
    required LichSuProvider? provider,
    required List<HoaDonLichSu> danhSachHoaDon,
  }) {
    if (provider != null && provider.dangTai && provider.danhSach.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider != null && provider.loi != null && provider.danhSach.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(provider.loi!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () => provider.taiLichSu(maKH!),
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      );
    }

    final list = danhSachHoaDon.isEmpty
        ? ListView(
            children: const [
              SizedBox(height: 120),
              Center(child: Text('Không tìm thấy đơn hàng nào')),
            ],
          )
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            itemCount: danhSachHoaDon.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final hoaDon = danhSachHoaDon[index];
              return TheHoaDon(
                hoaDon: hoaDon,
                onTap: () => _openInvoiceDetail(hoaDon),
              );
            },
          );

    if (provider == null || maKH == null) return list;
    return RefreshIndicator(
      onRefresh: () => provider.taiLichSu(maKH),
      child: list,
    );
  }
}

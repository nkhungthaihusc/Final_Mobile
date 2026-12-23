import 'package:flutter/material.dart';

import '../../core/models/don_hang.dart';
import '../../core/theme/app_colors.dart';
import 'widgets/header_lich_su.dart';
import 'widgets/the_don_hang.dart';

class LichSuMuaHangPage extends StatefulWidget {
  const LichSuMuaHangPage({
    super.key,
    this.orders = const [],
    this.tenKhachHang = '',
    this.maKhachHang = '',
  });

  final List<DonHang> orders;
  final String tenKhachHang;
  final String maKhachHang;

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

  @override
  Widget build(BuildContext context) {
    final danhSachLoc = widget.orders.where((don) {
      final q = _tuKhoa.trim().toLowerCase();
      if (q.isEmpty) return true;
      return don.tenSach.toLowerCase().contains(q) ||
          don.maDon.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          HeaderLichSu(
            tenKhachHang: widget.tenKhachHang.isEmpty
                ? 'Khách hàng'
                : widget.tenKhachHang,
            maKhachHang: widget.maKhachHang.isEmpty ? '--' : widget.maKhachHang,
            searchController: _searchController,
            onSearchChanged: (value) => setState(() => _tuKhoa = value),
          ),
          const SizedBox(height: 36),
          Expanded(
            child: danhSachLoc.isEmpty
                ? const Center(child: Text('Không tìm thấy đơn hàng nào'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                    itemCount: danhSachLoc.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) =>
                        TheDonHang(donHang: danhSachLoc[index]),
                  ),
          ),
        ],
      ),
    );
  }
}

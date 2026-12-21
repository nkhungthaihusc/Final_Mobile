import 'package:flutter/material.dart';

import 'models/don_hang.dart';
import 'widgets/header_lich_su.dart';
import 'widgets/the_don_hang.dart';

class LichSuMuaHangPage extends StatefulWidget {
  const LichSuMuaHangPage({
    super.key,
    this.showBottomNav = true,
  });

  final bool showBottomNav;

  @override
  State<LichSuMuaHangPage> createState() => _LichSuMuaHangPageState();
}

class _LichSuMuaHangPageState extends State<LichSuMuaHangPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<DonHang> _tatCaDonHang = duLieuMauDonHang();

  int _currentTab = 2;
  String _tuKhoa = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final danhSachLoc = _tatCaDonHang.where((don) {
      final q = _tuKhoa.trim().toLowerCase();
      if (q.isEmpty) return true;
      return don.tenSach.toLowerCase().contains(q) ||
          don.maDon.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7F9),
      body: Column(
        children: [
          HeaderLichSu(
            tenKhachHang: 'Minh Anh',
            maKhachHang: 'KH001',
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
      bottomNavigationBar: widget.showBottomNav ? _buildBottomNav() : null,
    );
  }

  Widget _buildBottomNav() {
    const items = [
      (Icons.home_outlined, 'Trang chủ'),
      (Icons.shopping_cart_outlined, 'Giỏ hàng'),
      (Icons.receipt_long, 'Lịch sử'),
      (Icons.person_outline, 'Tài khoản'),
    ];

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final isSelected = _currentTab == index;
          final color = isSelected ? const Color(0xFFF27B21) : Colors.black87;

          return InkWell(
            onTap: () => setState(() => _currentTab = index),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(items[index].$1, color: color, size: 24),
                  const SizedBox(height: 4),
                  Text(
                    items[index].$2,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: color,
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}

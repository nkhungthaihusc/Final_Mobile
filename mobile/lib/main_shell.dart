import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/models/book_model.dart';
import 'core/providers/auth_provider.dart';
import 'core/providers/gio_hang_provider.dart';
import 'core/providers/home_provider.dart';
import 'core/providers/lich_su_provider.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_colors.dart';
import 'core/widgets/app_toast.dart';
import 'features/auth/login_page.dart';
import 'features/gio_hang/gio_hang.dart';
import 'features/history/history_page.dart';
import 'features/home_page/book_detail_page.dart';
import 'features/home_page/home_page.dart';
import 'features/setting_page/setting_page.dart';

/// Khung điều hướng chính với thanh bottom bar nổi gồm 4 tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;
  int? _lastMaKh;
  String? _activeCategoryId;
  String _activeSearchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<HomeProvider>().taiDuLieuTrangChu(
            makh: context.read<AuthProvider>().user?.makh,
          );
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final maKh = context.watch<AuthProvider>().user?.makh;
    if (maKh == _lastMaKh) return;
    _lastMaKh = maKh;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _syncUserData(maKh);
    });
  }

  void _syncUserData(int? maKh) {
    final home = context.read<HomeProvider>();
    final gioHang = context.read<GioHangProvider>();
    final lichSu = context.read<LichSuProvider>();
    if (maKh == null) {
      home.xoaDonMoiNhat();
      gioHang.clear();
      lichSu.clear();
      return;
    }
    home.taiDonMoiNhat(maKh);
    gioHang.taiGioHang(maKh);
    lichSu.taiLichSu(maKh);
  }

  void _openLogin() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginPage()),
    );
  }

  Future<bool> _handleAddToCart(BookModel book, {int quantity = 1}) async {
    final makh = context.read<AuthProvider>().user?.makh;
    if (makh == null) {
      AppToast.info(
        context,
        'Vui lòng đăng nhập để thêm sách vào giỏ',
        actionLabel: 'Đăng nhập',
        onAction: _openLogin,
      );
      return false;
    }
    final err = await context
        .read<GioHangProvider>()
        .themVaoGio(makh, book.id, soluong: quantity);
    if (!mounted) return false;
    if (err != null) {
      AppToast.error(context, err);
      return false;
    }
    setState(() => _currentIndex = 1);
    AppToast.success(context, 'Đã thêm "${book.title}" vào giỏ hàng');
    return true;
  }

  void _openBookDetail(BookModel book) {
    final categories = context.read<HomeProvider>().categories;
    String? categoryLabel;
    for (final c in categories) {
      if (c.id == book.categoryId) {
        categoryLabel = c.label;
        break;
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BookDetailPage(
          book: book,
          categoryLabel: categoryLabel,
          onAddToCart: (b, qty) => _handleAddToCart(b, quantity: qty),
        ),
      ),
    );
  }

  void _handleOrderCompleted(int makh, int totalAmount) {
    context.read<HomeProvider>().taiDonMoiNhat(makh);
    context.read<LichSuProvider>().taiLichSu(makh);
    NotificationService.instance.showOrderSuccess(totalAmount);
  }

  void _handleFilterChanged(String? maLoai, String search) {
    _activeCategoryId = maLoai;
    _activeSearchQuery = search;
    context.read<HomeProvider>().taiSach(maLoai: maLoai, search: search);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final home = context.watch<HomeProvider>();

    final pages = [
      HomePage(
        user: user,
        latestOrder: home.latestOrder,
        categories: home.categories,
        books: home.books,
        isLoading: home.dangTai,
        errorMessage: home.loi,
        onRefresh: () => home.taiDuLieuTrangChu(
          makh: user?.makh,
          maLoai: _activeCategoryId,
          search: _activeSearchQuery,
        ),
        onFilterChanged: _handleFilterChanged,
        onOrderTap: () => setState(() => _currentIndex = 2),
        onBookTap: _openBookDetail,
        onAddToCart: _handleAddToCart,
      ),
      GioHangPage(
        onLoginTap: _openLogin,
        onOrderCompleted: _handleOrderCompleted,
      ),
      LichSuMuaHangPage(onLoginTap: _openLogin),
      SettingPage(onLoginTap: _openLogin),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 6, 16, 12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.1),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              _BottomNavItem(
                icon: Icons.home_outlined,
                activeIcon: Icons.home_rounded,
                label: 'Trang chủ',
                isSelected: _currentIndex == 0,
                onTap: () => setState(() => _currentIndex = 0),
              ),
              _BottomNavItem(
                icon: Icons.shopping_cart_outlined,
                activeIcon: Icons.shopping_cart_rounded,
                label: 'Giỏ hàng',
                isSelected: _currentIndex == 1,
                onTap: () => setState(() => _currentIndex = 1),
              ),
              _BottomNavItem(
                icon: Icons.receipt_long_outlined,
                activeIcon: Icons.receipt_long_rounded,
                label: 'Lịch sử',
                isSelected: _currentIndex == 2,
                onTap: () => setState(() => _currentIndex = 2),
              ),
              _BottomNavItem(
                icon: Icons.person_outline_rounded,
                activeIcon: Icons.person_rounded,
                label: 'Tài khoản',
                isSelected: _currentIndex == 3,
                onTap: () => setState(() => _currentIndex = 3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  const _BottomNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final IconData activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textPrimary;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isSelected ? activeIcon : icon,
                color: color,
                size: 24,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

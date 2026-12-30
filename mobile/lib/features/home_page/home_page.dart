import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/models/book_model.dart';
import '../../../core/models/order_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_toast.dart';
import 'widgets/category_section.dart';
import 'widgets/featured_books_section.dart';
import 'widgets/home_header.dart';

/// Màn hình Trang chủ (ráp từ các widget nhỏ trong thư mục widgets/).
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.user,
    this.latestOrder,
    this.categories = const [],
    this.books = const [],
    this.isLoading = false,
    this.errorMessage,
    this.onRefresh,
    this.onFilterChanged,
    this.onNotificationTap,
    this.onOrderTap,
    this.onSeeAllTap,
    this.onBookTap,
    this.onAddToCart,
  });

  final KhachHang? user;
  final OrderSummaryModel? latestOrder;
  final List<BookCategory> categories;
  final List<BookModel> books;
  final bool isLoading;
  final String? errorMessage;

  final Future<void> Function()? onRefresh;
  final void Function(String? categoryId, String search)? onFilterChanged;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onOrderTap;
  final VoidCallback? onSeeAllTap;
  final ValueChanged<BookModel>? onBookTap;
  final ValueChanged<BookModel>? onAddToCart;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  String? _selectedCategoryId;

  List<BookModel> get _visibleBooks {
    if (widget.onFilterChanged != null) return widget.books;
    final query = _searchQuery.trim().toLowerCase();
    return widget.books.where((book) {
      final matchesCategory =
          _selectedCategoryId == null || book.categoryId == _selectedCategoryId;
      final matchesQuery = query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _handleCategoryTap(String? categoryId) {
    setState(() {
      if (categoryId == null) {
        _selectedCategoryId = null;
      } else {
        _selectedCategoryId =
            _selectedCategoryId == categoryId ? null : categoryId;
      }
    });
    widget.onFilterChanged?.call(_selectedCategoryId, _searchQuery);
  }

  void _handleSearchChanged(String value) {
    setState(() => _searchQuery = value);
    if (widget.onFilterChanged == null) return;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      widget.onFilterChanged?.call(_selectedCategoryId, value);
    });
  }

  void _handleClearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() => _searchQuery = '');
    widget.onFilterChanged?.call(_selectedCategoryId, '');
  }

  void _handleSeeAllTap() {
    if (widget.onSeeAllTap != null) {
      widget.onSeeAllTap!();
      return;
    }
    _searchDebounce?.cancel();
    _searchController.clear();
    setState(() {
      _selectedCategoryId = null;
      _searchQuery = '';
    });
    widget.onFilterChanged?.call(null, '');
  }

  void _showMessage(String message) => AppToast.info(context, message);

  @override
  Widget build(BuildContext context) {
    final scrollView = SingleChildScrollView(
      physics: widget.onRefresh != null
          ? const AlwaysScrollableScrollPhysics()
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HomeHeader(
            user: widget.user,
            latestOrder: widget.latestOrder,
            searchController: _searchController,
            onSearchChanged: _handleSearchChanged,
            onClearSearch: _handleClearSearch,
            onNotificationTap: widget.onNotificationTap ??
                () => _showMessage('Chưa có thông báo mới'),
            onOrderTap: widget.onOrderTap,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategorySection(
                  categories: widget.categories,
                  selectedCategoryId: _selectedCategoryId,
                  onCategoryTap: _handleCategoryTap,
                ),
                const SizedBox(height: 24),
                if (widget.isLoading && widget.books.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (widget.errorMessage != null && widget.books.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 32),
                      child: Column(
                        children: [
                          Text(
                            widget.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          if (widget.onRefresh != null) ...[
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: widget.onRefresh,
                              child: const Text('Thử lại'),
                            ),
                          ],
                        ],
                      ),
                    ),
                  )
                else
                  FeaturedBooksSection(
                    books: _visibleBooks,
                    onSeeAllTap: _handleSeeAllTap,
                    onBookTap: widget.onBookTap ??
                        (book) => _showMessage('Chi tiết sách "${book.title}"'),
                    onAddToCart: widget.onAddToCart,
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      body: widget.onRefresh != null
          ? RefreshIndicator(onRefresh: widget.onRefresh!, child: scrollView)
          : scrollView,
    );
  }
}

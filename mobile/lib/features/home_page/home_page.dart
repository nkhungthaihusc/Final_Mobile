import 'package:flutter/material.dart';

import '../../../core/models/book_model.dart';
import '../../../core/models/order_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import 'widgets/category_section.dart';
import 'widgets/featured_books_section.dart';
import 'widgets/home_header.dart';

/// Màn hình Trang chủ (ráp từ các widget nhỏ trong thư mục widgets/).
///
/// Truyền dữ liệu thật và callback từ Provider/Repository khi kết nối backend.
class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.user,
    this.latestOrder,
    this.categories = const [],
    this.books = const [],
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
  String _searchQuery = '';
  String? _selectedCategoryId;

  List<BookModel> get _filteredBooks {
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
    _searchController.dispose();
    super.dispose();
  }

  void _handleCategoryTap(String categoryId) {
    setState(() {
      _selectedCategoryId = _selectedCategoryId == categoryId ? null : categoryId;
    });
  }

  void _handleClearSearch() {
    _searchController.clear();
    setState(() => _searchQuery = '');
  }

  void _handleAddToCart(BookModel book) {
    if (widget.onAddToCart != null) {
      widget.onAddToCart!(book);
      return;
    }
    _showMessage('Đã thêm "${book.title}" vào giỏ hàng');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeHeader(
              user: widget.user,
              latestOrder: widget.latestOrder,
              searchController: _searchController,
              onSearchChanged: (value) => setState(() => _searchQuery = value),
              onClearSearch: _handleClearSearch,
              onNotificationTap: widget.onNotificationTap ??
                  () => _showMessage('Chưa có thông báo mới'),
              onOrderTap: widget.onOrderTap ??
                  () => _showMessage(
                        widget.latestOrder == null
                            ? 'Chưa có đơn hàng'
                            : 'Xem đơn hàng ${widget.latestOrder!.orderCode}',
                      ),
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
                  FeaturedBooksSection(
                    books: _filteredBooks,
                    onSeeAllTap: widget.onSeeAllTap ??
                        () => _showMessage('Xem tất cả sách'),
                    onBookTap: widget.onBookTap ??
                        (book) => _showMessage('Chi tiết sách "${book.title}"'),
                    onAddToCart: _handleAddToCart,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

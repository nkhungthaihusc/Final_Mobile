import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/models/book_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/book_cover_image.dart';

/// Màn hình chi tiết một cuốn sách kèm chọn số lượng và thêm vào giỏ hàng.
class BookDetailPage extends StatefulWidget {
  const BookDetailPage({
    super.key,
    required this.book,
    this.categoryLabel,
    this.onAddToCart,
  });

  final BookModel book;
  final String? categoryLabel;
  final Future<bool> Function(BookModel book, int quantity)? onAddToCart;

  @override
  State<BookDetailPage> createState() => _BookDetailPageState();
}

class _BookDetailPageState extends State<BookDetailPage> {
  int _quantity = 1;
  bool _submitting = false;

  bool get _outOfStock => widget.book.stock != null && widget.book.stock! <= 0;

  void _changeQuantity(int delta) {
    final next = _quantity + delta;
    if (next < 1) return;
    final stock = widget.book.stock;
    if (stock != null && stock > 0 && next > stock) return;
    setState(() => _quantity = next);
  }

  Future<void> _handleAddToCart() async {
    if (_outOfStock || _submitting || widget.onAddToCart == null) return;
    setState(() => _submitting = true);
    final added = await widget.onAddToCart!(widget.book, _quantity);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (added && Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final stock = book.stock;
    final stockLabel = stock == null
        ? 'Còn hàng'
        : (stock > 0 ? 'Còn $stock cuốn' : 'Hết hàng');
    final categoryText = (widget.categoryLabel ?? '').isNotEmpty
        ? widget.categoryLabel!
        : book.categoryId;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _DetailHeaderCover(book: book),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            if (categoryText.isNotEmpty)
                              _InfoBadge(
                                label: categoryText,
                                bgColor: const Color(0xFFFFF1E4),
                                textColor: AppColors.primary,
                              ),
                            _InfoBadge(
                              label: stockLabel,
                              bgColor: _outOfStock
                                  ? const Color(0xFFFFEBEE)
                                  : AppColors.successBg,
                              textColor: _outOfStock
                                  ? AppColors.danger
                                  : AppColors.successText,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          book.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          book.author.isEmpty ? 'Đang cập nhật tác giả' : book.author,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          book.formattedPrice,
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Thông tin sách',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              _DetailRow(label: 'Mã sách', value: book.id),
                              if (categoryText.isNotEmpty)
                                _DetailRow(label: 'Danh mục', value: categoryText),
                              if (book.volume != null && book.volume!.isNotEmpty)
                                _DetailRow(label: 'Số tập', value: book.volume!),
                              if (stock != null)
                                _DetailRow(label: 'Tồn kho', value: '$stock cuốn'),
                              if (book.createdAt != null)
                                _DetailRow(
                                  label: 'Ngày nhập',
                                  value: DateFormat('dd/MM/yyyy')
                                      .format(book.createdAt!),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.fieldSurface,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed:
                              _quantity > 1 ? () => _changeQuantity(-1) : null,
                          icon: const Icon(Icons.remove_rounded, size: 20),
                        ),
                        SizedBox(
                          width: 28,
                          child: Text(
                            '$_quantity',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: _outOfStock ||
                                  (stock != null && _quantity >= stock)
                              ? null
                              : () => _changeQuantity(1),
                          icon: const Icon(Icons.add_rounded, size: 20),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed:
                            (_outOfStock || _submitting || widget.onAddToCart == null)
                                ? null
                                : _handleAddToCart,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(26),
                          ),
                        ),
                        icon: _submitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.add_shopping_cart_rounded),
                        label: Text(
                          _outOfStock ? 'Hết hàng' : 'Thêm vào giỏ',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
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

class _DetailHeaderCover extends StatelessWidget {
  const _DetailHeaderCover({required this.book});

  final BookModel book;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, topPadding + 10, 16, 26),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => Navigator.maybePop(context),
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.textPrimary,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Chi tiết sách',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: 190,
            height: 256,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            clipBehavior: Clip.antiAlias,
            child: BookCoverImage(
              source: book.coverUrl,
              placeholder: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: book.coverColors,
                  ),
                ),
                alignment: Alignment.center,
                padding: const EdgeInsets.all(16),
                child: Text(
                  book.title,
                  textAlign: TextAlign.center,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.label,
    required this.bgColor,
    required this.textColor,
  });

  final String label;
  final Color bgColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

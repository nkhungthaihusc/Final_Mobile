import 'package:flutter/material.dart';

import '../../../core/models/book_model.dart';
import '../../../core/theme/app_colors.dart';
import 'book_card.dart';

/// Khu vực hiển thị tiêu đề "Sách nổi bật", nút "Xem tất cả" và lưới thẻ sách.
class FeaturedBooksSection extends StatelessWidget {
  const FeaturedBooksSection({
    super.key,
    required this.books,
    this.onSeeAllTap,
    this.onBookTap,
    this.onAddToCart,
  });

  final List<BookModel> books;
  final VoidCallback? onSeeAllTap;
  final ValueChanged<BookModel>? onBookTap;
  final ValueChanged<BookModel>? onAddToCart;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Text(
                'Sách nổi bật',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: onSeeAllTap,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Xem tất cả',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (books.isEmpty)
          const _EmptyBooksMessage()
        else
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: books.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 268,
            ),
            itemBuilder: (context, index) {
              final book = books[index];
              return BookCard(
                book: book,
                onTap: onBookTap == null ? null : () => onBookTap!(book),
                onAddToCart: onAddToCart == null ? null : () => onAddToCart!(book),
              );
            },
          ),
      ],
    );
  }
}

class _EmptyBooksMessage extends StatelessWidget {
  const _EmptyBooksMessage();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.fieldSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.menu_book_outlined,
            size: 36,
            color: AppColors.textMuted,
          ),
          SizedBox(height: 8),
          Text(
            'Không tìm thấy sách phù hợp',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

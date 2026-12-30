import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/models/book_model.dart';
import '../../../core/models/don_hang.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/book_cover_image.dart';

/// Thẻ hiển thị mã hóa đơn trên màn hình Lịch sử mua hàng.
class TheHoaDon extends StatelessWidget {
  const TheHoaDon({
    super.key,
    required this.hoaDon,
    required this.onTap,
  });

  final HoaDonLichSu hoaDon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ngay = hoaDon.ngayMua == null
        ? null
        : DateFormat('dd/MM/yyyy HH:mm').format(hoaDon.ngayMua!);

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF1E4),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            hoaDon.maDon,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PaymentStatusChip(daThanhToan: hoaDon.daThanhToan),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      ngay != null
                          ? '${hoaDon.tongSoLuong} cuốn • ${formatVnd(hoaDon.tongTien)} • $ngay'
                          : '${hoaDon.tongSoLuong} cuốn • ${formatVnd(hoaDon.tongTien)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.chevron_right_rounded,
                size: 22,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PaymentStatusChip extends StatelessWidget {
  const PaymentStatusChip({super.key, required this.daThanhToan});

  final bool daThanhToan;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: daThanhToan ? AppColors.successBg : const Color(0xFFFFE5D3),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        daThanhToan ? 'Đã thanh toán' : 'Chưa thanh toán',
        style: TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w600,
          color: daThanhToan ? AppColors.successText : AppColors.primary,
        ),
      ),
    );
  }
}

/// Thẻ hiển thị từng cuốn sách bên trong chi tiết hóa đơn.
class TheDonHang extends StatelessWidget {
  const TheDonHang({
    super.key,
    required this.donHang,
  });

  final DonHang donHang;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: BookCoverImage(
              source: donHang.anhUrl,
              width: 64,
              height: 88,
              placeholder: _PlaceholderCover(
                title: donHang.tenSach,
                color: donHang.mauBia,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  donHang.tenSach,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Số lượng: ${donHang.soLuong}',
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  formatVnd(donHang.gia),
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderCover extends StatelessWidget {
  const _PlaceholderCover({
    required this.title,
    required this.color,
  });

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 64,
      height: 88,
      color: color,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Text(
        title,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

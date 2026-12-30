import 'package:flutter/material.dart';
import '../../../core/models/book_model.dart';
import '../../../core/theme/app_colors.dart';


class HeaderGioHang extends StatelessWidget {
  final int tongtien;
  final int tongsoluong;
  final bool chontatca;
  final ValueChanged<bool> onChonTatCa;
  final VoidCallback onXoaTatCa;
  final VoidCallback? onQuayLai;

  const HeaderGioHang({
    super.key,
    required this.tongtien,
    required this.tongsoluong,
    required this.chontatca,
    required this.onChonTatCa,
    required this.onXoaTatCa,
    this.onQuayLai,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          decoration: const BoxDecoration(
            gradient: AppColors.headerGradient,
          ),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 48),
          child: SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: onQuayLai ?? () => Navigator.maybePop(context),
                      icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.surface,
                        foregroundColor: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Giỏ hàng',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatVnd(tongtien),
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '$tongsoluong cuốn sách',
                            style: const TextStyle(
                              color: Color(0xFF3A2A1A),
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.shopping_basket,
                      size: 64,
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Positioned(
          left: 16,
          right: 16,
          bottom: -24,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F000000),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => onChonTatCa(!chontatca),
                    borderRadius: BorderRadius.circular(16),
                    child: Row(
                      children: [
                        Checkbox(
                          value: chontatca,
                          onChanged: (value) {
                            if (value != null) onChonTatCa(value);
                          },
                          activeColor: AppColors.primary,
                        ),
                        const Flexible(
                          child: Text(
                            'Chọn tất cả',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(width: 1, height: 24, color: AppColors.divider),
                Expanded(
                  child: InkWell(
                    onTap: onXoaTatCa,
                    borderRadius: BorderRadius.circular(16),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.delete_outline),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Xóa tất cả',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

}
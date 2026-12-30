//thẻ sản phẩm
import 'package:flutter/material.dart';
import '../../../core/models/book_model.dart';
import '../../../core/models/sp_giohang.dart';
import '../../../core/theme/app_colors.dart';

class TheSp extends StatelessWidget {
  final SpGioHang sp;
  final ValueChanged<bool> onChon;
  final VoidCallback onTang;
  final VoidCallback onGiam;
  final VoidCallback onXoa;
  const TheSp({
    super.key,
    required this.sp,
    required this.onChon,
    required this.onTang,
    required this.onGiam,
    required this.onXoa,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.fieldSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Checkbox(
            value: sp.dachon,
            activeColor: AppColors.primary,
            onChanged: (v) => onChon(v ?? false),
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: _hinhSach(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sp.tensach,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  sp.tacgia,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  formatVnd(sp.gia),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                //tăng/giảm
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: sp.soluong > 1 ? onGiam : null,
                            icon: const Icon(Icons.remove, size: 18),
                          ),
                          Text(
                            '${sp.soluong}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: onTang,
                            icon: const Icon(Icons.add, size: 18),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: onXoa,
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _hinhSach() {
    if (sp.hinhanh.startsWith('http')) {
      return Image.network(
        sp.hinhanh,
        width: 64,
        height: 88,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _anhMacDinh(),
      );
    } else if (sp.hinhanh.isNotEmpty) {
      return Image.asset(
        sp.hinhanh,
        width: 64,
        height: 88,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _anhMacDinh(),
      );
    } else {
      return _anhMacDinh();
    }
  }

  Widget _anhMacDinh() {
    return Container(
      width: 64,
      height: 88,
      color: const Color(0xFFFFE5D0),
      child: const Icon(Icons.menu_book, color: AppColors.primary),
    );
  }
}

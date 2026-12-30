import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// Nút Đăng xuất nằm cuối màn hình Tài khoản.
class LogoutButton extends StatelessWidget {
  const LogoutButton({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 1, thickness: 1, color: AppColors.divider),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.logout_rounded,
                  color: AppColors.danger,
                  size: 23,
                ),
                SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Đăng xuất',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.danger,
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

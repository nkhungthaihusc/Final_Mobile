import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';

/// Header cong màu cam của màn hình Tài khoản: tiêu đề, nút sửa, avatar và mã khách hàng.
class AccountHeader extends StatelessWidget {
  const AccountHeader({
    super.key,
    required this.user,
    this.onEditTap,
  });

  final KhachHang? user;
  final VoidCallback? onEditTap;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 26),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Tài khoản',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 27,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (user != null) ...[
                const SizedBox(width: 12),
                Material(
                  color: AppColors.surface,
                  shape: const CircleBorder(),
                  elevation: 1,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  child: InkWell(
                    onTap: onEditTap,
                    customBorder: const CircleBorder(),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.edit_outlined,
                        color: AppColors.textPrimary,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _ProfileAvatar(
                avatarUrl: null,
                fullName: user?.hoten ?? '',
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user == null || user!.hoten.trim().isEmpty
                          ? 'Chưa đăng nhập'
                          : user!.hoten,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      user == null
                          ? 'Đăng nhập để quản lý đơn hàng'
                          : 'Mã KH: ${user!.makh}',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textPrimary.withValues(alpha: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const _BooksDecoration(),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({
    required this.avatarUrl,
    required this.fullName,
  });

  final String? avatarUrl;
  final String fullName;

  @override
  Widget build(BuildContext context) {
    final trimmed = fullName.trim();
    final initial = trimmed.isEmpty ? 'U' : trimmed.characters.first.toUpperCase();

    return Container(
      width: 76,
      height: 76,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFF1E4),
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null && avatarUrl!.isNotEmpty
          ? Image.network(
              avatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _InitialFallback(initial: initial),
            )
          : _InitialFallback(initial: initial),
    );
  }
}

class _InitialFallback extends StatelessWidget {
  const _InitialFallback({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

/// Minh họa nhỏ 2 cuốn sách xếp chồng ở góc phải header giống mockup.
class _BooksDecoration extends StatelessWidget {
  const _BooksDecoration();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 76,
      height: 68,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 6,
            child: Transform.rotate(
              angle: -0.14,
              child: const _MiniBook(
                coverColor: Color(0xFFE57368),
                spineColor: Color(0xFFC9584E),
                width: 68,
                height: 26,
              ),
            ),
          ),
          Positioned(
            top: 8,
            child: Transform.rotate(
              angle: -0.2,
              child: const _MiniBook(
                coverColor: Color(0xFF5386E4),
                spineColor: Color(0xFF3969C7),
                width: 64,
                height: 26,
                hasRibbon: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniBook extends StatelessWidget {
  const _MiniBook({
    required this.coverColor,
    required this.spineColor,
    required this.width,
    required this.height,
    this.hasRibbon = false,
  });

  final Color coverColor;
  final Color spineColor;
  final double width;
  final double height;
  final bool hasRibbon;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: coverColor,
            borderRadius: BorderRadius.circular(6),
            border: Border(
              bottom: BorderSide(color: spineColor, width: 4),
              left: BorderSide(color: spineColor, width: 5),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.14),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          alignment: Alignment.centerRight,
          child: Container(
            width: width * 0.72,
            height: 8,
            margin: const EdgeInsets.only(right: 4, top: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8EE),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        if (hasRibbon)
          Positioned(
            right: 14,
            bottom: -4,
            child: Transform.rotate(
              angle: math.pi / 24,
              child: Container(
                width: 7,
                height: 14,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFA726),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

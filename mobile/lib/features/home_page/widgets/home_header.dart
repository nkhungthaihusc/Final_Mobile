import 'package:flutter/material.dart';

import '../../../core/models/order_model.dart';
import '../../../core/models/user_model.dart';
import '../../../core/theme/app_colors.dart';
import 'home_search_bar.dart';
import 'latest_order_card.dart';

/// Header cong màu cam của Trang chủ: lời chào, thông báo, đơn gần nhất và ô tìm kiếm.
class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.user,
    required this.latestOrder,
    required this.searchController,
    required this.onSearchChanged,
    this.onClearSearch,
    this.onNotificationTap,
    this.onOrderTap,
  });

  final UserModel? user;
  final OrderSummaryModel? latestOrder;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback? onClearSearch;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onOrderTap;

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 22),
      decoration: const BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GreetingRow(
            user: user,
            onNotificationTap: onNotificationTap,
          ),
          if (latestOrder != null) ...[
            const SizedBox(height: 18),
            LatestOrderCard(
              order: latestOrder!,
              onTap: onOrderTap,
            ),
          ],
          const SizedBox(height: 16),
          HomeSearchBar(
            controller: searchController,
            onChanged: onSearchChanged,
            onClear: onClearSearch,
          ),
        ],
      ),
    );
  }
}

class _GreetingRow extends StatelessWidget {
  const _GreetingRow({
    required this.user,
    this.onNotificationTap,
  });

  final UserModel? user;
  final VoidCallback? onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final fullName = user?.fullName ?? '';
    final greeting = user == null || user!.greetingName.trim().isEmpty
        ? 'Khách'
        : user!.greetingName;

    return Row(
      children: [
        _UserAvatar(avatarUrl: user?.avatarUrl, fullName: fullName),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Xin chào,',
                style: TextStyle(
                  fontSize: 13.5,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                greeting,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        Material(
          color: AppColors.surface,
          shape: const CircleBorder(),
          elevation: 1,
          shadowColor: Colors.black.withValues(alpha: 0.12),
          child: InkWell(
            onTap: onNotificationTap,
            customBorder: const CircleBorder(),
            child: const SizedBox(
              width: 44,
              height: 44,
              child: Icon(
                Icons.notifications_none_rounded,
                color: AppColors.textPrimary,
                size: 23,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({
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
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFFFFF1E4),
        border: Border.all(color: Colors.white, width: 2),
      ),
      clipBehavior: Clip.antiAlias,
      child: avatarUrl != null && avatarUrl!.isNotEmpty
          ? Image.network(
              avatarUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => _AvatarInitial(initial: initial),
            )
          : _AvatarInitial(initial: initial),
    );
  }
}

class _AvatarInitial extends StatelessWidget {
  const _AvatarInitial({required this.initial});

  final String initial;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../core/models/order_model.dart';
import '../../../core/theme/app_colors.dart';

/// Khối hiển thị đơn hàng gần nhất và thanh tiến độ giao hàng trên header Trang chủ.
class LatestOrderCard extends StatelessWidget {
  const LatestOrderCard({
    super.key,
    required this.order,
    this.onTap,
  });

  final OrderSummaryModel order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text(
                            'Đơn gần nhất',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          _PaymentStatusBadge(status: order.status),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        order.orderCode,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.5,
                          height: 1.1,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.darkBadge,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.north_east_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.itemCountLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  order.formattedTotal,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _OrderProgressStepper(currentStep: order.progressStep),
          ],
        ),
      ),
    );
  }
}

class _PaymentStatusBadge extends StatelessWidget {
  const _PaymentStatusBadge({required this.status});

  final OrderPaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final isPaid = status == OrderPaymentStatus.paid;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isPaid ? AppColors.darkBadge : Colors.white.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPaid ? Icons.check_rounded : Icons.schedule_rounded,
            size: 13,
            color: isPaid ? AppColors.headerTop : AppColors.primary,
          ),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: isPaid ? Colors.white : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderProgressStepper extends StatelessWidget {
  const _OrderProgressStepper({required this.currentStep});

  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final clampedStep = currentStep.clamp(0, 3);

    return Row(
      children: [
        _StepCircle(state: _stateFor(0, clampedStep), isShippingStep: false),
        Expanded(child: _DottedLine(isActive: clampedStep >= 1)),
        _StepCircle(state: _stateFor(1, clampedStep), isShippingStep: false),
        Expanded(child: _DottedLine(isActive: clampedStep >= 2)),
        _StepCircle(state: _stateFor(2, clampedStep), isShippingStep: true),
        Expanded(child: _DottedLine(isActive: clampedStep >= 3)),
        _StepCircle(state: _stateFor(3, clampedStep), isShippingStep: false),
      ],
    );
  }

  _StepState _stateFor(int index, int activeStep) {
    if (index < activeStep) return _StepState.done;
    if (index == activeStep) return _StepState.current;
    return _StepState.upcoming;
  }
}

enum _StepState { done, current, upcoming }

class _StepCircle extends StatelessWidget {
  const _StepCircle({
    required this.state,
    required this.isShippingStep,
  });

  final _StepState state;
  final bool isShippingStep;

  @override
  Widget build(BuildContext context) {
    switch (state) {
      case _StepState.done:
        return Container(
          width: 24,
          height: 24,
          decoration: const BoxDecoration(
            color: AppColors.darkBadge,
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_rounded, size: 14, color: Colors.white),
        );
      case _StepState.current:
        return Container(
          width: 28,
          height: 28,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isShippingStep ? Icons.local_shipping_rounded : Icons.check_rounded,
            size: 16,
            color: AppColors.primary,
          ),
        );
      case _StepState.upcoming:
        return Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: AppColors.darkBadge.withValues(alpha: 0.45),
              width: 1.5,
            ),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 13,
            color: AppColors.darkBadge.withValues(alpha: 0.5),
          ),
        );
    }
  }
}

class _DottedLine extends StatelessWidget {
  const _DottedLine({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final dotColor = isActive
        ? AppColors.darkBadge
        : AppColors.darkBadge.withValues(alpha: 0.3);

    return LayoutBuilder(
      builder: (context, constraints) {
        const dotSize = 3.0;
        const gap = 4.0;
        final count = (constraints.maxWidth / (dotSize + gap)).floor().clamp(2, 30);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(
            count,
            (_) => Container(
              width: dotSize,
              height: dotSize,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
          ),
        );
      },
    );
  }
}

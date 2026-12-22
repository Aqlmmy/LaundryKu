import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../data/models/order_model.dart';

/// Badge status pengerjaan pesanan laundry.
class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      OrderStatus.pendingConfirmation => (
          AppColors.warning.withValues(alpha: 0.14),
          AppColors.warning,
        ),
      OrderStatus.accepted ||
      OrderStatus.washing ||
      OrderStatus.drying ||
      OrderStatus.ironing =>
        (AppColors.primaryLight, AppColors.primaryDark),
      OrderStatus.completed || OrderStatus.pickedUp => (
          AppColors.success.withValues(alpha: 0.14),
          AppColors.success,
        ),
      OrderStatus.rejected => (
          AppColors.danger.withValues(alpha: 0.12),
          AppColors.danger,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

/// Badge status pembayaran yang terpisah dari status pengerjaan pesanan.
class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({super.key, required this.status});

  final PaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final isPaid = status == PaymentStatus.paid;
    final bgColor = isPaid
        ? AppColors.success.withValues(alpha: 0.14)
        : AppColors.danger.withValues(alpha: 0.12);
    final textColor = isPaid ? AppColors.success : AppColors.danger;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../data/models/order_model.dart';

/// Komponen timeline 7 tahap status proses laundry.
class OrderProgressTimeline extends StatelessWidget {
  const OrderProgressTimeline({super.key, required this.currentStatus});

  final OrderStatus currentStatus;

  @override
  Widget build(BuildContext context) {
    final currentIndex = OrderStatus.values.indexOf(currentStatus);

    return Column(
      children: List.generate(OrderStatus.values.length, (index) {
        final step = OrderStatus.values[index];
        final isCompleted = index < currentIndex;
        final isCurrent = index == currentIndex;
        final isLast = index == OrderStatus.values.length - 1;

        final dotColor =
            (isCompleted || isCurrent) ? AppColors.primary : AppColors.border;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.primary
                        : isCompleted
                            ? AppColors.primaryLight
                            : AppColors.background,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: dotColor,
                      width: isCurrent ? 2 : 1.5,
                    ),
                  ),
                  child: isCompleted
                      ? const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: AppColors.primary,
                        )
                      : isCurrent
                          ? const Center(
                              child: SizedBox(
                                width: 6,
                                height: 6,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                            )
                          : null,
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 18,
                    color: isCompleted ? AppColors.primary : AppColors.border,
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Text(
                  step.label,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isCurrent ? FontWeight.w600 : FontWeight.w400,
                    color: (isCompleted || isCurrent)
                        ? AppColors.textPrimary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

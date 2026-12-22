import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../../shared/widgets/laundry_card.dart';
import '../../../shared/widgets/offline_cache_banner.dart';
import '../../../shared/widgets/order_detail_sheet.dart';
import '../../../shared/widgets/order_status_badge.dart';
import '../controllers/customer_history_controller.dart';

/// Tab History untuk melihat daftar riwayat pesanan Customer dari Firestore (Milestone 06C).
class CustomerHistoryTab extends GetView<CustomerHistoryController> {
  const CustomerHistoryTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Riwayat Pesanan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Ketuk salah satu pesanan untuk melihat detail lengkapnya.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                Obx(() {
                  if (controller.isLoading.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (controller.errorMessage.value.isNotEmpty) {
                    return LaundryCard(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.cloud_off_rounded,
                            color: AppColors.danger,
                            size: 36,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.errorMessage.value,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: controller.subscribeHistoryOrders,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(140, 44),
                            ),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (controller.historyOrders.isEmpty) {
                    return const EmptyStateCard(
                      icon: Icons.history_rounded,
                      title: 'Belum ada riwayat pesanan',
                      description:
                          'Riwayat pesanan laundry yang telah Anda buat akan tersimpan dan tampil di halaman ini.',
                    );
                  }

                  return Column(
                    children: [
                      if (controller.isOfflineCache.value)
                        OfflineCacheBanner(
                          onRetry: controller.subscribeHistoryOrders,
                        ),
                      ...controller.historyOrders.map((order) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: InkWell(
                            onTap: () => OrderDetailSheet.show(context, order),
                            borderRadius: BorderRadius.circular(18),
                            child: LaundryCard(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          order.serviceName,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.textSecondary,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${order.orderNumber} • ${Formatters.dateTime(order.createdAt)}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Berat: ${Formatters.weightKg(order.weightKg)}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        Formatters.rupiah(order.estimatedCost),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    children: [
                                      OrderStatusBadge(
                                          status: order.orderStatus),
                                      PaymentStatusBadge(
                                        status: order.paymentStatus,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

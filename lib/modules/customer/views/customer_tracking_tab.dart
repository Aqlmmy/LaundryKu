import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../../shared/widgets/laundry_card.dart';
import '../../../shared/widgets/offline_cache_banner.dart';
import '../../../shared/widgets/order_progress_timeline.dart';
import '../../../shared/widgets/order_status_badge.dart';
import '../controllers/customer_tracking_controller.dart';

/// Tab Tracking untuk memantau progres pesanan aktif Customer dari Firestore (Milestone 06C).
class CustomerTrackingTab extends GetView<CustomerTrackingController> {
  const CustomerTrackingTab({super.key});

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
                  'Tracking Pesanan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pantau tahapan proses cucian dan status pembayaran secara terpisah.',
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
                            onPressed: controller.subscribeActiveOrders,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(140, 44),
                            ),
                            child: const Text('Coba Lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  if (controller.activeOrders.isEmpty) {
                    return const EmptyStateCard(
                      icon: Icons.track_changes_rounded,
                      title: 'Belum ada pesanan aktif',
                      description:
                          'Pesanan laundry yang sedang diproses akan tampil lengkap dengan progres statusnya di sini.',
                    );
                  }

                  return Column(
                    children: [
                      if (controller.isOfflineCache.value)
                        OfflineCacheBanner(
                          onRetry: controller.subscribeActiveOrders,
                        ),
                      ...controller.activeOrders.map((order) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: LaundryCard(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      order.orderNumber,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    OrderStatusBadge(status: order.orderStatus),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 6,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const Text(
                                      'Pembayaran:',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    PaymentStatusBadge(
                                      status: order.paymentStatus,
                                    ),
                                  ],
                                ),
                                const Divider(
                                  height: 22,
                                  color: AppColors.border,
                                ),
                                _buildInfoRow('Layanan', order.serviceName),
                                const SizedBox(height: 6),
                                _buildInfoRow(
                                  'Estimasi Berat',
                                  Formatters.weightKg(order.estimatedWeight),
                                ),
                                if (order.actualWeight != null) ...[
                                  const SizedBox(height: 6),
                                  _buildInfoRow(
                                    'Berat Aktual',
                                    Formatters.weightKg(order.actualWeight!),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                _buildInfoRow(
                                  'Estimasi Biaya',
                                  Formatters.rupiah(order.estimatedPrice),
                                ),
                                if (order.finalPrice != null) ...[
                                  const SizedBox(height: 6),
                                  _buildInfoRow(
                                    'Biaya Final',
                                    Formatters.rupiah(order.finalPrice!),
                                  ),
                                ],
                                if (order.estimatedCompletion != null) ...[
                                  const SizedBox(height: 6),
                                  _buildInfoRow(
                                    'Estimasi Selesai',
                                    Formatters.dateTime(
                                      order.estimatedCompletion!,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                const Text(
                                  'Progres Cucian',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                OrderProgressTimeline(
                                  currentStatus: order.orderStatus,
                                ),
                              ],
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

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

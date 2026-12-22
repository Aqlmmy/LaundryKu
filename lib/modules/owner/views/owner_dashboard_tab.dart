import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../../shared/widgets/laundry_card.dart';
import '../../../shared/widgets/order_status_badge.dart';
import '../../auth/controllers/auth_controller.dart';
import '../controllers/owner_main_controller.dart';
import '../controllers/owner_orders_controller.dart';
import 'owner_order_detail_sheet.dart';

/// Tab Dashboard Owner LaundryKu (Milestone 05).
class OwnerDashboardTab extends StatelessWidget {
  const OwnerDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final mainController = Get.find<OwnerMainController>();
    final ordersController = Get.find<OwnerOrdersController>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 580),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildHeader(authController),
                const SizedBox(height: 18),
                Obx(() {
                  return _buildRevenueBanner(
                    ordersController.paidRevenueTotal,
                    ordersController.totalOrdersCount,
                  );
                }),
                const SizedBox(height: 20),
                Obx(() {
                  return GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.55,
                    children: [
                      _buildStatCard(
                        label: 'Total Pesanan',
                        value: '${ordersController.totalOrdersCount}',
                        icon: Icons.receipt_long_rounded,
                        color: AppColors.primary,
                      ),
                      _buildStatCard(
                        label: 'Menunggu Konfirmasi',
                        value: '${ordersController.pendingCount}',
                        icon: Icons.hourglass_top_rounded,
                        color: AppColors.warning,
                      ),
                      _buildStatCard(
                        label: 'Sedang Diproses',
                        value: '${ordersController.processingCount}',
                        icon: Icons.local_laundry_service_rounded,
                        color: AppColors.primaryDark,
                      ),
                      _buildStatCard(
                        label: 'Selesai',
                        value: '${ordersController.completedCount}',
                        icon: Icons.check_circle_outline_rounded,
                        color: AppColors.success,
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => mainController.changeTab(1),
                        icon: const Icon(Icons.list_alt_rounded, size: 18),
                        label: const Text('Kelola Pesanan'),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(0, 48),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => mainController.changeTab(2),
                        icon: const Icon(
                          Icons.design_services_rounded,
                          size: 18,
                        ),
                        label: const Text('Kelola Layanan'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                          minimumSize: const Size(0, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pesanan Terbaru',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    TextButton(
                      onPressed: () => mainController.changeTab(1),
                      child: const Text('Lihat Semua'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Obx(() {
                  final recent = ordersController.recentOrders;
                  if (recent.isEmpty) {
                    return const EmptyStateCard(
                      icon: Icons.receipt_long_rounded,
                      title: 'Belum ada pesanan',
                      description: 'Pesanan pelanggan akan muncul di sini.',
                    );
                  }
                  return Column(
                    children: recent.map((order) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          onTap: () =>
                              OwnerOrderDetailSheet.show(context, order.id),
                          borderRadius: BorderRadius.circular(18),
                          child: LaundryCard(
                            padding: const EdgeInsets.all(14),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${order.orderNumber} • ${order.customerName}',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${order.serviceName} (${Formatters.weightKg(order.weightKg)})',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 6,
                                        children: [
                                          OrderStatusBadge(
                                            status: order.orderStatus,
                                          ),
                                          PaymentStatusBadge(
                                            status: order.paymentStatus,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  Formatters.rupiah(order.estimatedCost),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(AuthController authController) {
    return Row(
      children: [
        Expanded(
          child: Obx(() {
            final profile = authController.currentUserProfile.value;
            final ownerName = (profile?.name.isNotEmpty ?? false)
                ? profile!.name
                : 'Pemilik LaundryKu';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Halo, Owner Outlet 👋',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  ownerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            );
          }),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            'Data Demo',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRevenueBanner(int revenue, int totalOrders) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ringkasan Pendapatan (Demo)',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$totalOrders Pesanan',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            Formatters.rupiah(revenue),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Angka berasal dari data simulasi lokal berstatus Lunas.',
            style: TextStyle(fontSize: 11, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return LaundryCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 22),
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/order_model.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../../shared/widgets/laundry_card.dart';
import '../../../shared/widgets/offline_cache_banner.dart';
import '../../../shared/widgets/order_status_badge.dart';
import '../controllers/owner_orders_controller.dart';
import 'owner_order_detail_sheet.dart';

/// Tab Manajemen Pesanan Owner terhubung ke Cloud Firestore (Milestone 06C).
class OwnerOrdersTab extends GetView<OwnerOrdersController> {
  const OwnerOrdersTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 580),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Manajemen Pesanan',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: controller.searchController,
                      onChanged: controller.onSearchChanged,
                      decoration: const InputDecoration(
                        hintText: 'Cari nomor pesanan, pelanggan, atau layanan',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: Obx(() {
              final selected = controller.selectedStatusFilter.value;
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _buildFilterChip(
                    label: 'Semua',
                    isSelected: selected == null,
                    onTap: () => controller.setStatusFilter(null),
                  ),
                  ...OrderStatus.values.map(
                    (status) => _buildFilterChip(
                      label: status.label,
                      isSelected: selected == status,
                      onTap: () => controller.setStatusFilter(status),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 8),
          Obx(() {
            if (!controller.isOfflineCache.value) {
              return const SizedBox.shrink();
            }
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: OfflineCacheBanner(
                    onRetry: controller.subscribeOrders,
                  ),
                ),
              ),
            );
          }),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }

              if (controller.errorMessage.value.isNotEmpty) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: LaundryCard(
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
                          onPressed: controller.subscribeOrders,
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(140, 44),
                          ),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final list = controller.filteredOrders;
              if (list.isEmpty) {
                return const SingleChildScrollView(
                  padding: EdgeInsets.all(20),
                  child: EmptyStateCard(
                    icon: Icons.search_off_rounded,
                    title: 'Pesanan tidak ditemukan',
                    description:
                        'Belum ada pesanan masuk atau ubah kata kunci serta filter status.',
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final order = list[index];
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 580),
                      child: InkWell(
                        onTap: () =>
                            OwnerOrderDetailSheet.show(context, order.id),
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
                                  Text(
                                    order.orderNumber,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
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
                              const SizedBox(height: 4),
                              Text(
                                '${order.customerName} • ${order.serviceName}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${Formatters.dateTime(order.createdAt)} • ${Formatters.weightKg(order.weightKg)}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  OrderStatusBadge(status: order.orderStatus),
                                  PaymentStatusBadge(
                                    status: order.paymentStatus,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primaryLight,
        backgroundColor: AppColors.surface,
        labelStyle: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? AppColors.primaryDark : AppColors.textSecondary,
        ),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.border,
        ),
      ),
    );
  }
}

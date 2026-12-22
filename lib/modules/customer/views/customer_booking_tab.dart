import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/empty_state_card.dart';
import '../../../shared/widgets/laundry_card.dart';
import '../../../shared/widgets/offline_cache_banner.dart';
import '../controllers/customer_booking_controller.dart';
import '../controllers/customer_main_controller.dart';

/// Tab Booking untuk membuat pesanan laundry ke Cloud Firestore (Milestone 06C).
class CustomerBookingTab extends GetView<CustomerBookingController> {
  const CustomerBookingTab({super.key});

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
                  'Booking Laundry',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pilih layanan laundry dan masukkan estimasi berat pakaian Anda.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '1. Pilih Layanan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Obx(() {
                  if (controller.isLoadingServices.value) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 28),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  if (controller.servicesError.value.isNotEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: LaundryCard(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            const Icon(
                              Icons.cloud_off_rounded,
                              color: AppColors.danger,
                              size: 30,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              controller.servicesError.value,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: controller.subscribeActiveServices,
                              style: ElevatedButton.styleFrom(
                                minimumSize: const Size(140, 42),
                              ),
                              child: const Text('Coba Lagi'),
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  if (controller.services.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: EmptyStateCard(
                        icon: Icons.local_laundry_service_outlined,
                        title: 'Layanan belum tersedia',
                        description:
                            'Belum ada layanan laundry aktif yang dapat dipesan saat ini.',
                      ),
                    );
                  }

                  final selectedId = controller.selectedService.value?.id;
                  return Column(
                    children: [
                      if (controller.isOfflineServices.value)
                        OfflineCacheBanner(
                          onRetry: controller.subscribeActiveServices,
                        ),
                      ...controller.services.map((service) {
                        final isSelected = service.id == selectedId;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            onTap: () => controller.selectService(service),
                            borderRadius: BorderRadius.circular(18),
                            child: Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppColors.primaryLight
                                    : AppColors.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.primary
                                      : AppColors.border,
                                  width: isSelected ? 1.5 : 1,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.surface
                                          : AppColors.primaryLight,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      service.icon,
                                      color: AppColors.primary,
                                      size: 22,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          service.name,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        if (service.description.isNotEmpty) ...[
                                          const SizedBox(height: 2),
                                          Text(
                                            service.description,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                        const SizedBox(height: 6),
                                        Text(
                                          '${Formatters.rupiah(service.pricePerKg)}/kg • Est. ${service.estimatedDuration}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primaryDark,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    isSelected
                                        ? Icons.check_circle_rounded
                                        : Icons.radio_button_unchecked_rounded,
                                    color: isSelected
                                        ? AppColors.primary
                                        : AppColors.textSecondary,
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
                const SizedBox(height: 14),
                const Text(
                  '2. Estimasi Berat & Catatan',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: controller.weightController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  onChanged: controller.onWeightChanged,
                  decoration: const InputDecoration(
                    labelText: 'Estimasi Berat (kg)',
                    hintText: 'Contoh: 3 atau 2.5',
                    prefixIcon: Icon(Icons.scale_rounded),
                    suffixText: 'kg',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller.notesController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Tambahan (Opsional)',
                    hintText: 'Contoh: Pisahkan pakaian putih',
                    prefixIcon: Icon(Icons.note_alt_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                Obx(() {
                  final selected = controller.selectedService.value;
                  final weight = controller.parsedWeight.value;
                  final estimated = controller.estimatedCost;

                  return LaundryCard(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Ringkasan Pemesanan',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildSummaryRow(
                          'Layanan',
                          selected?.name ?? 'Belum dipilih',
                        ),
                        const SizedBox(height: 6),
                        _buildSummaryRow(
                          'Estimasi Berat',
                          weight > 0 ? Formatters.weightKg(weight) : '-',
                        ),
                        const Divider(height: 20, color: AppColors.border),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Estimasi Biaya',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              Formatters.rupiah(estimated),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }),
                Obx(() {
                  if (controller.formError.value.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Container(
                    margin: const EdgeInsets.only(top: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.danger.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text(
                      controller.formError.value,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.danger,
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 20),
                Obx(() {
                  final submitting = controller.isSubmitting.value;
                  return ElevatedButton(
                    onPressed: submitting
                        ? null
                        : () async {
                            final selectedName =
                                controller.selectedService.value?.name ?? '';
                            final weight = controller.parsedWeight.value;
                            final estimated = controller.estimatedCost;
                            final orderId = await controller.submitOrder();
                            if (orderId != null && context.mounted) {
                              _showBookingSuccessDialog(
                                context,
                                orderId: orderId,
                                serviceName: selectedName,
                                weight: weight,
                                estimatedCost: estimated,
                              );
                            }
                          },
                    child: submitting
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text('Konfirmasi Booking'),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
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

  void _showBookingSuccessDialog(
    BuildContext context, {
    required String orderId,
    required String serviceName,
    required double weight,
    required int estimatedCost,
  }) {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Booking Berhasil Dibuat',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ID Pesanan: $orderId'),
              const SizedBox(height: 4),
              Text('Layanan: $serviceName'),
              const SizedBox(height: 4),
              Text('Estimasi Berat: ${Formatters.weightKg(weight)}'),
              const SizedBox(height: 4),
              Text('Estimasi Biaya: ${Formatters.rupiah(estimatedCost)}'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Silakan antar pakaian Anda ke outlet LaundryKu. Pantau status pesanan pada menu Tracking.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                controller.resetForm();
                if (Get.isRegistered<CustomerMainController>()) {
                  Get.find<CustomerMainController>().changeTab(2);
                }
              },
              child: const Text('Lihat Tracking'),
            ),
          ],
        );
      },
    );
  }
}

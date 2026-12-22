import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/order_model.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/order_progress_timeline.dart';
import '../../../shared/widgets/order_status_badge.dart';
import '../controllers/owner_orders_controller.dart';

/// Bottom sheet detail pesanan & aksi simulasi status untuk Owner (Milestone 05).
class OwnerOrderDetailSheet extends StatelessWidget {
  const OwnerOrderDetailSheet({super.key, required this.orderId});

  final String orderId;

  static Future<void> show(BuildContext context, String orderId) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => OwnerOrderDetailSheet(orderId: orderId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OwnerOrdersController>();

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        minChildSize: 0.5,
        maxChildSize: 0.92,
        builder: (context, scrollController) {
          return Obx(() {
            final order = controller.orders.firstWhereOrNull(
              (o) => o.id == orderId,
            );
            if (order == null) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Pesanan tidak ditemukan.')),
              );
            }

            final nextStatus = controller.nextStatusFor(order.orderStatus);

            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Detail Pesanan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'Simulasi Demo',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildRow('Nomor Pesanan', order.orderNumber),
                  _buildRow('Pelanggan', order.customerName),
                  if (order.customerPhone.isNotEmpty)
                    _buildRow('No. HP', order.customerPhone),
                  _buildRow('Layanan', order.serviceName),
                  _buildRow(
                      'Tanggal Masuk', Formatters.dateTime(order.createdAt)),
                  _buildRow('Berat', Formatters.weightKg(order.weightKg)),
                  _buildRow(
                    'Estimasi Biaya',
                    Formatters.rupiah(order.estimatedCost),
                  ),
                  _buildRow(
                    'Catatan',
                    order.notes.isNotEmpty ? order.notes : 'Tidak ada catatan',
                  ),
                  const Divider(height: 24, color: AppColors.border),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Status Pesanan',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      OrderStatusBadge(status: order.orderStatus),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Status Pembayaran',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      PaymentStatusBadge(status: order.paymentStatus),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Timeline Proses Laundry',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  OrderProgressTimeline(currentStatus: order.orderStatus),
                  const SizedBox(height: 20),
                  if (order.orderStatus == OrderStatus.pendingConfirmation) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              controller.rejectOrder(order.id);
                              Navigator.of(context).pop();
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.danger,
                              side: const BorderSide(color: AppColors.danger),
                              minimumSize: const Size(0, 48),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text('Tolak Pesanan'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => controller.acceptOrder(order.id),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                            child: const Text('Terima Pesanan'),
                          ),
                        ),
                      ],
                    ),
                  ] else if (nextStatus != null) ...[
                    ElevatedButton(
                      onPressed: () => controller.updateOrderStatus(
                        order.id,
                        nextStatus,
                      ),
                      child: Text('Lanjut ke: ${nextStatus.label}'),
                    ),
                  ],
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Tutup'),
                  ),
                ],
              ),
            );
          });
        },
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 124,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          Expanded(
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
      ),
    );
  }
}

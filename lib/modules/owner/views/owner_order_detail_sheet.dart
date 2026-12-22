import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../data/models/order_model.dart';
import '../../../data/models/order_status_log_model.dart';
import '../../../shared/helpers/formatters.dart';
import '../../../shared/widgets/order_progress_timeline.dart';
import '../../../shared/widgets/order_status_badge.dart';
import '../controllers/owner_orders_controller.dart';

/// Bottom sheet detail pesanan & pengelolaan status oleh Owner (Milestone 06C).
class OwnerOrderDetailSheet extends StatefulWidget {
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
  State<OwnerOrderDetailSheet> createState() => _OwnerOrderDetailSheetState();
}

class _OwnerOrderDetailSheetState extends State<OwnerOrderDetailSheet> {
  final TextEditingController _actualWeightController = TextEditingController();
  bool _weightInitialized = false;

  @override
  void dispose() {
    _actualWeightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<OwnerOrdersController>();

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.84,
        minChildSize: 0.5,
        maxChildSize: 0.94,
        builder: (context, scrollController) {
          return Obx(() {
            final order = controller.orders.firstWhereOrNull(
              (o) => o.id == widget.orderId,
            );
            if (order == null) {
              return const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Pesanan tidak ditemukan.')),
              );
            }

            if (!_weightInitialized) {
              _actualWeightController.text =
                  order.actualWeight?.toString() ?? '';
              _weightInitialized = true;
            }

            final nextStatus = controller.nextStatusFor(order.orderStatus);
            final submitting = controller.isSubmitting.value;

            return SingleChildScrollView(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(
                24,
                16,
                24,
                24 + MediaQuery.of(context).viewInsets.bottom,
              ),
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
                  const Text(
                    'Detail Pesanan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildRow('Nomor Pesanan', order.orderNumber),
                  _buildRow('Pelanggan', order.customerName),
                  if (order.customerPhone.isNotEmpty)
                    _buildRow('No. HP', order.customerPhone),
                  _buildRow('Layanan', order.serviceName),
                  _buildRow(
                    'Tanggal Masuk',
                    Formatters.dateTime(order.createdAt),
                  ),
                  _buildRow(
                    'Estimasi Berat',
                    Formatters.weightKg(order.estimatedWeight),
                  ),
                  if (order.actualWeight != null)
                    _buildRow(
                      'Berat Aktual',
                      Formatters.weightKg(order.actualWeight!),
                    ),
                  _buildRow(
                    'Tarif per kg',
                    Formatters.rupiah(order.pricePerKg),
                  ),
                  _buildRow(
                    'Estimasi Biaya',
                    Formatters.rupiah(order.estimatedPrice),
                  ),
                  if (order.finalPrice != null)
                    _buildRow(
                      'Biaya Final',
                      Formatters.rupiah(order.finalPrice!),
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
                  if (!order.orderStatus.isTerminal) ...[
                    const SizedBox(height: 18),
                    const Text(
                      'Berat Aktual & Biaya Final',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _actualWeightController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[0-9.,]'),
                              ),
                            ],
                            decoration: const InputDecoration(
                              hintText: 'Contoh: 3.2',
                              suffixText: 'kg',
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: submitting
                              ? null
                              : () {
                                  final parsed = double.tryParse(
                                    _actualWeightController.text
                                        .trim()
                                        .replaceAll(',', '.'),
                                  );
                                  controller.updateActualWeight(
                                    orderId: order.id,
                                    actualWeight: parsed ?? 0,
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(110, 52),
                          ),
                          child: const Text('Simpan'),
                        ),
                      ],
                    ),
                  ],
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
                  const SizedBox(height: 18),
                  if (order.orderStatus == OrderStatus.pendingConfirmation) ...[
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: submitting
                                ? null
                                : () => controller.rejectOrder(order.id),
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
                            onPressed: submitting
                                ? null
                                : () => controller.acceptOrder(order.id),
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
                      onPressed: submitting
                          ? null
                          : () => controller.updateOrderStatus(
                                order.id,
                                nextStatus,
                              ),
                      child: Text('Lanjut ke: ${nextStatus.label}'),
                    ),
                  ],
                  if (order.orderStatus != OrderStatus.rejected &&
                      order.paymentStatus == PaymentStatus.unpaid) ...[
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: submitting
                          ? null
                          : () => controller.updatePaymentStatus(
                                orderId: order.id,
                                paymentStatus: PaymentStatus.paid,
                              ),
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: const Text('Tandai Pembayaran Lunas'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.success,
                        side: const BorderSide(color: AppColors.success),
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Text(
                    'Riwayat Perubahan Status',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<OrderStatusLogModel>>(
                    stream: controller.watchOrderLogs(order.id),
                    builder: (context, snapshot) {
                      final logs = snapshot.data ?? const [];
                      if (logs.isEmpty) {
                        return const Text(
                          'Belum ada catatan perubahan status.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        );
                      }
                      return Column(
                        children: logs.map((log) {
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${log.oldStatus.label} → ${log.newStatus.label}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                Text(
                                  Formatters.dateTime(log.timestamp),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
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

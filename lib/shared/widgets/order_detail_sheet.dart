import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../data/models/order_model.dart';
import '../helpers/formatters.dart';
import 'order_status_badge.dart';

/// Bottom sheet detail pesanan untuk halaman History.
class OrderDetailSheet extends StatelessWidget {
  const OrderDetailSheet({super.key, required this.order});

  final OrderModel order;

  static Future<void> show(BuildContext context, OrderModel order) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => OrderDetailSheet(order: order),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                if (order.isDemo)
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
                      'Data Demo',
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
            _buildRow('Layanan', order.serviceName),
            _buildRow(
              'Estimasi Berat',
              Formatters.weightKg(order.estimatedWeight),
            ),
            if (order.actualWeight != null)
              _buildRow(
                'Berat Aktual',
                Formatters.weightKg(order.actualWeight!),
              ),
            _buildRow('Tarif per kg', Formatters.rupiah(order.pricePerKg)),
            _buildRow(
              'Estimasi Biaya',
              Formatters.rupiah(order.estimatedPrice),
            ),
            if (order.finalPrice != null)
              _buildRow(
                'Biaya Final',
                Formatters.rupiah(order.finalPrice!),
              ),
            _buildRow('Tanggal Pesan', Formatters.dateTime(order.createdAt)),
            if (order.estimatedFinishAt != null)
              _buildRow(
                'Estimasi Selesai',
                Formatters.dateTime(order.estimatedFinishAt!),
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
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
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

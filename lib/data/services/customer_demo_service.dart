import 'package:flutter/material.dart';

import '../models/laundry_service_model.dart';
import '../models/order_model.dart';

/// Penyedia data contoh layanan dan pesanan laundry lokal (Milestone 04A & 04B).
///
/// Dipisahkan dari UI agar mudah diganti dengan Cloud Firestore pada
/// Milestone 06.
class CustomerDemoService {
  const CustomerDemoService();

  List<LaundryServiceModel> getDemoServices() {
    return const [
      LaundryServiceModel(
        id: 'demo_cuci_kering',
        name: 'Cuci Kering Lipat',
        description: 'Cuci bersih, kering mesin, dan lipat rapi.',
        pricePerKg: 6000,
        estimatedDuration: '1 - 2 hari',
        icon: Icons.local_laundry_service_rounded,
      ),
      LaundryServiceModel(
        id: 'demo_cuci_setrika',
        name: 'Cuci Setrika Reguler',
        description: 'Cuci bersih, setrika uap, dan wangi tahan lama.',
        pricePerKg: 8000,
        estimatedDuration: '2 hari',
        icon: Icons.iron_rounded,
      ),
      LaundryServiceModel(
        id: 'demo_express',
        name: 'Cuci Setrika Express',
        description: 'Layanan prioritas selesai lebih cepat.',
        pricePerKg: 12000,
        estimatedDuration: '1 hari',
        icon: Icons.flash_on_rounded,
      ),
      LaundryServiceModel(
        id: 'demo_bed_cover',
        name: 'Cuci Selimut & Bed Cover',
        description: 'Perawatan khusus bahan tebal dan besar.',
        pricePerKg: 15000,
        estimatedDuration: '2 - 3 hari',
        icon: Icons.bed_rounded,
      ),
    ];
  }

  /// Data demo pesanan aktif untuk tampilan Tracking sebelum integrasi Firestore.
  List<OrderModel> getDemoActiveOrders() {
    final now = DateTime.now();
    return [
      OrderModel(
        id: 'demo_active_1',
        orderNumber: 'LK-DEMO-001',
        serviceId: 'demo_cuci_setrika',
        serviceName: 'Cuci Setrika Reguler',
        pricePerKg: 8000,
        weightKg: 3.5,
        estimatedCost: 28000,
        notes: 'Pisahkan pakaian putih.',
        orderStatus: OrderStatus.washing,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: now.subtract(const Duration(hours: 5)),
        estimatedFinishAt: now.add(const Duration(days: 1, hours: 12)),
        isDemo: true,
      ),
      OrderModel(
        id: 'demo_active_2',
        orderNumber: 'LK-DEMO-002',
        serviceId: 'demo_express',
        serviceName: 'Cuci Setrika Express',
        pricePerKg: 12000,
        weightKg: 2.0,
        estimatedCost: 24000,
        notes: 'Siap diambil di outlet.',
        orderStatus: OrderStatus.completed,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: now.subtract(const Duration(days: 1)),
        estimatedFinishAt: now.subtract(const Duration(hours: 2)),
        isDemo: true,
      ),
    ];
  }

  /// Data demo riwayat pesanan untuk tampilan History sebelum integrasi Firestore.
  List<OrderModel> getDemoHistoryOrders() {
    final now = DateTime.now();
    return [
      OrderModel(
        id: 'demo_history_1',
        orderNumber: 'LK-DEMO-098',
        serviceId: 'demo_cuci_kering',
        serviceName: 'Cuci Kering Lipat',
        pricePerKg: 6000,
        weightKg: 4.0,
        estimatedCost: 24000,
        notes: 'Lipat rapi tanpa pewangi.',
        orderStatus: OrderStatus.pickedUp,
        paymentStatus: PaymentStatus.paid,
        createdAt: now.subtract(const Duration(days: 5)),
        estimatedFinishAt: now.subtract(const Duration(days: 3)),
        isDemo: true,
      ),
      OrderModel(
        id: 'demo_history_2',
        orderNumber: 'LK-DEMO-095',
        serviceId: 'demo_bed_cover',
        serviceName: 'Cuci Selimut & Bed Cover',
        pricePerKg: 15000,
        weightKg: 2.5,
        estimatedCost: 37500,
        notes: '',
        orderStatus: OrderStatus.completed,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: now.subtract(const Duration(days: 9)),
        estimatedFinishAt: now.subtract(const Duration(days: 6)),
        isDemo: true,
      ),
    ];
  }
}

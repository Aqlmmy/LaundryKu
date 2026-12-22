import 'package:flutter/material.dart';

import '../models/laundry_service_model.dart';
import '../models/order_model.dart';

/// Penyedia data demo lokal untuk modul Owner (Milestone 05).
///
/// Dipisahkan dari UI agar mudah diganti dengan Cloud Firestore pada
/// Milestone 06.
class OwnerDemoService {
  const OwnerDemoService();

  List<OrderModel> getDemoOrders() {
    final now = DateTime.now();
    return [
      OrderModel(
        id: 'own_ord_1',
        orderNumber: 'LK-2026-101',
        customerName: 'Siti Rahma',
        customerPhone: '+6281234567890',
        serviceId: 'demo_cuci_setrika',
        serviceName: 'Cuci Setrika Reguler',
        pricePerKg: 8000,
        weightKg: 3.5,
        estimatedCost: 28000,
        notes: 'Pisahkan pakaian putih.',
        orderStatus: OrderStatus.pendingConfirmation,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: now.subtract(const Duration(minutes: 45)),
        estimatedFinishAt: now.add(const Duration(days: 2)),
        isDemo: true,
      ),
      OrderModel(
        id: 'own_ord_2',
        orderNumber: 'LK-2026-100',
        customerName: 'Andi Pratama',
        customerPhone: '+6281298765432',
        serviceId: 'demo_express',
        serviceName: 'Cuci Setrika Express',
        pricePerKg: 12000,
        weightKg: 2.0,
        estimatedCost: 24000,
        notes: 'Mohon selesai besok pagi.',
        orderStatus: OrderStatus.washing,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: now.subtract(const Duration(hours: 4)),
        estimatedFinishAt: now.add(const Duration(hours: 20)),
        isDemo: true,
      ),
      OrderModel(
        id: 'own_ord_3',
        orderNumber: 'LK-2026-099',
        customerName: 'Dewi Lestari',
        customerPhone: '+6281345678901',
        serviceId: 'demo_cuci_kering',
        serviceName: 'Cuci Kering Lipat',
        pricePerKg: 6000,
        weightKg: 5.0,
        estimatedCost: 30000,
        notes: 'Lipat rapi.',
        orderStatus: OrderStatus.ironing,
        paymentStatus: PaymentStatus.paid,
        createdAt: now.subtract(const Duration(hours: 12)),
        estimatedFinishAt: now.add(const Duration(hours: 8)),
        isDemo: true,
      ),
      OrderModel(
        id: 'own_ord_4',
        orderNumber: 'LK-2026-098',
        customerName: 'Rizky Hidayat',
        customerPhone: '+6281567890123',
        serviceId: 'demo_bed_cover',
        serviceName: 'Cuci Selimut & Bed Cover',
        pricePerKg: 15000,
        weightKg: 2.5,
        estimatedCost: 37500,
        notes: '',
        orderStatus: OrderStatus.completed,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: now.subtract(const Duration(days: 1, hours: 6)),
        estimatedFinishAt: now.subtract(const Duration(hours: 3)),
        isDemo: true,
      ),
      OrderModel(
        id: 'own_ord_5',
        orderNumber: 'LK-2026-097',
        customerName: 'Nadia Putri',
        customerPhone: '+6281789012345',
        serviceId: 'demo_cuci_setrika',
        serviceName: 'Cuci Setrika Reguler',
        pricePerKg: 8000,
        weightKg: 4.0,
        estimatedCost: 32000,
        notes: 'Sudah diambil pelanggan.',
        orderStatus: OrderStatus.pickedUp,
        paymentStatus: PaymentStatus.paid,
        createdAt: now.subtract(const Duration(days: 3)),
        estimatedFinishAt: now.subtract(const Duration(days: 1)),
        isDemo: true,
      ),
    ];
  }

  List<LaundryServiceModel> getDemoServices() {
    return const [
      LaundryServiceModel(
        id: 'demo_cuci_kering',
        name: 'Cuci Kering Lipat',
        description: 'Cuci bersih, kering mesin, dan lipat rapi.',
        pricePerKg: 6000,
        estimatedDuration: '1 - 2 hari',
        icon: Icons.local_laundry_service_rounded,
        isActive: true,
      ),
      LaundryServiceModel(
        id: 'demo_cuci_setrika',
        name: 'Cuci Setrika Reguler',
        description: 'Cuci bersih, setrika uap, dan wangi tahan lama.',
        pricePerKg: 8000,
        estimatedDuration: '2 hari',
        icon: Icons.iron_rounded,
        isActive: true,
      ),
      LaundryServiceModel(
        id: 'demo_express',
        name: 'Cuci Setrika Express',
        description: 'Layanan prioritas selesai lebih cepat.',
        pricePerKg: 12000,
        estimatedDuration: '1 hari',
        icon: Icons.flash_on_rounded,
        isActive: true,
      ),
      LaundryServiceModel(
        id: 'demo_bed_cover',
        name: 'Cuci Selimut & Bed Cover',
        description: 'Perawatan khusus bahan tebal dan besar.',
        pricePerKg: 15000,
        estimatedDuration: '2 - 3 hari',
        icon: Icons.bed_rounded,
        isActive: false,
      ),
    ];
  }

  Map<String, String> getDemoOutletInfo() {
    return const {
      'name': 'Outlet LaundryKu Pusat',
      'address': 'Jl. Merdeka No. 12 (Data Demo)',
      'hours': '08.00 - 20.00 WIB',
    };
  }
}

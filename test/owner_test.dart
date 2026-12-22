import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/repositories/service_repository.dart';
import 'package:laundryku/data/services/owner_demo_service.dart';
import 'package:laundryku/modules/owner/controllers/owner_orders_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_services_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_transactions_controller.dart';

import 'helpers/fake_service_repository.dart';

void main() {
  tearDown(Get.reset);

  group('OwnerOrdersController', () {
    test('loads demo orders, filters by status/search, and separates payment',
        () {
      Get.testMode = true;
      final controller = OwnerOrdersController(
        demoService: const OwnerDemoService(),
      );
      controller.onInit();

      expect(controller.totalOrdersCount, 5);
      expect(controller.pendingCount, 1);
      expect(controller.processingCount, 2);
      expect(controller.completedCount, 2);

      controller.setStatusFilter(OrderStatus.pendingConfirmation);
      expect(controller.filteredOrders.length, 1);
      expect(controller.filteredOrders.first.orderNumber, 'LK-2026-101');

      controller.setStatusFilter(null);
      controller.onSearchChanged('Andi');
      expect(controller.filteredOrders.length, 1);
      expect(controller.filteredOrders.first.customerName, 'Andi Pratama');

      controller.onSearchChanged('');
      controller.acceptOrder('own_ord_1');
      final acceptedOrder =
          controller.orders.firstWhere((o) => o.id == 'own_ord_1');
      expect(acceptedOrder.orderStatus, OrderStatus.accepted);
      expect(acceptedOrder.paymentStatus, PaymentStatus.unpaid);

      controller.updateOrderStatus('own_ord_1', OrderStatus.completed);
      final completedOrder =
          controller.orders.firstWhere((o) => o.id == 'own_ord_1');
      expect(completedOrder.orderStatus, OrderStatus.completed);
      expect(completedOrder.paymentStatus, PaymentStatus.unpaid);

      controller.onClose();
    });
  });

  group('OwnerServicesController', () {
    test('validates form and performs CRUD via ServiceRepository', () async {
      Get.testMode = true;
      final fakeRepo = FakeServiceRepository();
      final controller = OwnerServicesController(serviceRepository: fakeRepo);
      controller.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(controller.isLoading.value, isFalse);
      expect(controller.services.length, 2);

      expect(
        controller.validateServiceForm(
          name: '',
          rawPrice: '8000',
          rawEstimatedDays: '2',
        ),
        'Nama layanan wajib diisi.',
      );
      expect(
        controller.validateServiceForm(
          name: 'Cuci Kilat',
          rawPrice: '0',
          rawEstimatedDays: '2',
        ),
        'Harga per kg harus lebih besar dari 0.',
      );
      expect(
        controller.validateServiceForm(
          name: 'Cuci Kilat',
          rawPrice: '10000',
          rawEstimatedDays: '0',
        ),
        'Estimasi hari pengerjaan harus lebih besar dari 0.',
      );

      final addedOk = await controller.addService(
        name: 'Cuci Kilat',
        description: 'Selesai 1 hari',
        pricePerKg: 18000,
        estimatedDays: 1,
      );
      expect(addedOk, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(controller.services.length, 3);
      final added = controller.services.first;

      await controller.toggleServiceActive(added);
      await Future<void>.delayed(Duration.zero);
      expect(
        controller.services.firstWhere((s) => s.id == added.id).isActive,
        isFalse,
      );

      await controller.updateService(
        id: added.id,
        name: 'Cuci Super Kilat',
        description: '',
        pricePerKg: 20000,
        estimatedDays: 1,
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        controller.services.firstWhere((s) => s.id == added.id).name,
        'Cuci Super Kilat',
      );

      await controller.deleteService(added.id, name: 'Cuci Super Kilat');
      await Future<void>.delayed(Duration.zero);
      expect(controller.services.length, 2);

      controller.onClose();
      fakeRepo.dispose();
    });

    test('sets errorMessage when ServiceRepository stream emits error',
        () async {
      Get.testMode = true;
      final fakeRepo = FakeServiceRepository(
        emitError: const ServiceFailure('Akses ditolak.'),
      );
      final controller = OwnerServicesController(serviceRepository: fakeRepo);
      controller.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(controller.isLoading.value, isFalse);
      expect(controller.errorMessage.value, 'Akses ditolak.');

      controller.onClose();
      fakeRepo.dispose();
    });
  });

  group('OwnerTransactionsController', () {
    test('filters transactions by payment status and calculates totals', () {
      Get.testMode = true;
      final ordersController = OwnerOrdersController(
        demoService: const OwnerDemoService(),
      );
      ordersController.onInit();
      final txController = OwnerTransactionsController(
        ordersController: ordersController,
      );

      expect(txController.paidCount, 2);
      expect(txController.unpaidCount, 3);
      expect(txController.paidRevenueTotal, 62000);

      txController.setPaymentFilter(PaymentStatus.paid);
      expect(txController.filteredTransactions.length, 2);

      txController.setPaymentFilter(PaymentStatus.unpaid);
      expect(txController.filteredTransactions.length, 3);

      ordersController.onClose();
    });
  });
}

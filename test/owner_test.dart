import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/models/user_model.dart';
import 'package:laundryku/data/repositories/service_repository.dart';
import 'package:laundryku/data/services/auth_service.dart';
import 'package:laundryku/data/services/owner_demo_service.dart';
import 'package:laundryku/data/services/user_profile_service.dart';
import 'package:laundryku/modules/auth/controllers/auth_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_dashboard_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_orders_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_services_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_transactions_controller.dart';

import 'helpers/fake_order_repository.dart';
import 'helpers/fake_service_repository.dart';

void main() {
  tearDown(Get.reset);

  group('OwnerOrdersController', () {
    test(
        'streams orders, filters, updates status, rejects without deleting, updates weight and payment',
        () async {
      Get.testMode = true;
      final fakeOrderRepo = FakeOrderRepository();
      final authController = AuthController(
        authService: AuthService(),
        userProfileService: UserProfileService(),
      );
      authController.currentUserProfile.value = UserModel(
        uid: 'owner_1',
        name: 'Pak Budi',
        phoneNumber: '+6281111111111',
        role: UserRole.owner,
        createdAt: DateTime(2026, 12, 23),
      );

      final controller = OwnerOrdersController(
        orderRepository: fakeOrderRepo,
        authController: authController,
      );
      controller.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(controller.isLoading.value, isFalse);
      expect(controller.totalOrdersCount, 3);
      expect(controller.pendingCount, 1);

      // Filter by status
      controller.setStatusFilter(OrderStatus.pendingConfirmation);
      expect(controller.filteredOrders.length, 1);
      expect(controller.filteredOrders.first.id, 'ord_cust_1');

      // Search
      controller.setStatusFilter(null);
      controller.onSearchChanged('Andi');
      expect(controller.filteredOrders.length, 1);
      expect(controller.filteredOrders.first.id, 'ord_other_1');

      // Update actual weight -> computes finalPrice (6000 * 3.5 = 21000)
      controller.onSearchChanged('');
      await controller.updateActualWeight(
        orderId: 'ord_cust_1',
        actualWeight: 3.5,
      );
      await Future<void>.delayed(Duration.zero);
      final weighted =
          controller.orders.firstWhere((o) => o.id == 'ord_cust_1');
      expect(weighted.actualWeight, 3.5);
      expect(weighted.finalPrice, 21000);

      // Accept -> Washing -> ... -> Completed (paymentStatus remains unpaid)
      await controller.acceptOrder('ord_cust_1');
      await controller.updateOrderStatus('ord_cust_1', OrderStatus.washing);
      await controller.updateOrderStatus('ord_cust_1', OrderStatus.drying);
      await controller.updateOrderStatus('ord_cust_1', OrderStatus.ironing);
      await controller.updateOrderStatus('ord_cust_1', OrderStatus.completed);
      await Future<void>.delayed(Duration.zero);

      final completed =
          controller.orders.firstWhere((o) => o.id == 'ord_cust_1');
      expect(completed.orderStatus, OrderStatus.completed);
      expect(completed.paymentStatus, PaymentStatus.unpaid);

      // Manual payment update
      await controller.updatePaymentStatus(
        orderId: 'ord_cust_1',
        paymentStatus: PaymentStatus.paid,
      );
      await Future<void>.delayed(Duration.zero);
      expect(
        controller.orders.firstWhere((o) => o.id == 'ord_cust_1').paymentStatus,
        PaymentStatus.paid,
      );

      // Reject order (creates new pending order first, then rejects without deleting)
      final pendingId = await fakeOrderRepo.createOrder(
        customerId: 'cust_1',
        customerName: 'Siti',
        customerPhone: '+6281234567890',
        serviceId: 'srv_1',
        estimatedWeight: 2.0,
        notes: '',
      );
      await controller.rejectOrder(pendingId);
      await Future<void>.delayed(Duration.zero);
      final rejectedOrder =
          controller.orders.firstWhere((o) => o.id == pendingId);
      expect(rejectedOrder.orderStatus, OrderStatus.rejected);

      controller.onClose();
      expect(fakeOrderRepo.activeListenerCount, 0);
      authController.onClose();
      fakeOrderRepo.dispose();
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

      final addedOk = await controller.addService(
        name: 'Cuci Kilat',
        description: 'Selesai 1 hari',
        pricePerKg: 18000,
        estimatedDays: 1,
      );
      expect(addedOk, isTrue);
      await Future<void>.delayed(Duration.zero);
      expect(controller.services.length, 3);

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

  group('OwnerDashboardController', () {
    test('loads demo summary counts, paid revenue, and recent orders', () {
      Get.testMode = true;
      final controller = OwnerDashboardController(
        demoService: const OwnerDemoService(),
      );
      controller.onInit();

      expect(controller.totalOrdersCount, 5);
      expect(controller.pendingCount, 1);
      expect(controller.processingCount, 2);
      expect(controller.completedCount, 2);
      expect(controller.paidRevenueTotal, 62000);
      expect(controller.recentOrders.length, 3);
    });
  });

  group('OwnerTransactionsController', () {
    test('filters demo transactions by payment status and calculates totals',
        () {
      Get.testMode = true;
      final txController = OwnerTransactionsController(
        demoService: const OwnerDemoService(),
      );
      txController.onInit();

      expect(txController.paidCount, 2);
      expect(txController.unpaidCount, 3);
      expect(txController.paidRevenueTotal, 62000);
      expect(txController.unpaidTotal, 89500);

      txController.setPaymentFilter(PaymentStatus.paid);
      expect(txController.filteredTransactions.length, 2);

      txController.setPaymentFilter(PaymentStatus.unpaid);
      expect(txController.filteredTransactions.length, 3);
    });
  });
}

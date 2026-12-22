import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/services/owner_demo_service.dart';
import 'package:laundryku/modules/owner/controllers/owner_orders_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_services_controller.dart';
import 'package:laundryku/modules/owner/controllers/owner_transactions_controller.dart';

void main() {
  tearDown(Get.reset);

  group('OwnerOrdersController', () {
    test('loads demo orders, filters by status/search, and separates payment', () {
      Get.testMode = true;
      final controller = OwnerOrdersController(
        demoService: const OwnerDemoService(),
      );
      controller.onInit();

      expect(controller.totalOrdersCount, 5);
      expect(controller.pendingCount, 1);
      expect(controller.processingCount, 2);
      expect(controller.completedCount, 2);

      // Filter by status
      controller.setStatusFilter(OrderStatus.pendingConfirmation);
      expect(controller.filteredOrders.length, 1);
      expect(controller.filteredOrders.first.orderNumber, 'LK-2026-101');

      // Search query
      controller.setStatusFilter(null);
      controller.onSearchChanged('Andi');
      expect(controller.filteredOrders.length, 1);
      expect(controller.filteredOrders.first.customerName, 'Andi Pratama');

      // Advance status from pendingConfirmation -> accepted -> ... -> completed
      // PaymentStatus must remain unpaid unless explicitly paid.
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
    test('supports local add, update, toggle active, and delete', () {
      Get.testMode = true;
      final controller = OwnerServicesController(
        demoService: const OwnerDemoService(),
      );
      controller.onInit();

      final initialCount = controller.services.length;
      controller.addService(
        name: 'Cuci Kilat',
        description: 'Selesai 6 jam',
        pricePerKg: 18000,
        estimatedDuration: '6 jam',
      );
      expect(controller.services.length, initialCount + 1);
      final added = controller.services.first;
      expect(added.name, 'Cuci Kilat');
      expect(added.isActive, isTrue);

      controller.toggleServiceActive(added.id);
      expect(
        controller.services.firstWhere((s) => s.id == added.id).isActive,
        isFalse,
      );

      controller.updateService(
        id: added.id,
        name: 'Cuci Super Kilat',
        description: 'Selesai 4 jam',
        pricePerKg: 20000,
        estimatedDuration: '4 jam',
      );
      expect(
        controller.services.firstWhere((s) => s.id == added.id).name,
        'Cuci Super Kilat',
      );

      controller.deleteService(added.id);
      expect(controller.services.length, initialCount);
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

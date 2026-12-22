import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/modules/customer/controllers/customer_booking_controller.dart';
import 'package:laundryku/modules/customer/controllers/customer_history_controller.dart';
import 'package:laundryku/modules/customer/controllers/customer_tracking_controller.dart';

import 'helpers/fake_service_repository.dart';

void main() {
  tearDown(Get.reset);

  group('OrderStatus & PaymentStatus separation', () {
    test('completed order can remain unpaid', () {
      final order = OrderModel(
        id: '1',
        orderNumber: 'LK-001',
        serviceId: 's1',
        serviceName: 'Cuci Setrika',
        pricePerKg: 8000,
        weightKg: 3.0,
        estimatedCost: 24000,
        notes: '',
        orderStatus: OrderStatus.completed,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: DateTime(2026, 12, 23),
      );

      expect(order.orderStatus, OrderStatus.completed);
      expect(order.paymentStatus, PaymentStatus.unpaid);
      expect(order.paymentStatus.label, 'Belum Dibayar');
    });
  });

  group('CustomerBookingController', () {
    test('loads only active services, validates form, and calculates cost',
        () async {
      final fakeRepo = FakeServiceRepository();
      final controller = CustomerBookingController(
        serviceRepository: fakeRepo,
      );
      controller.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(controller.services.length, 1);
      expect(controller.services.first.isActive, isTrue);

      expect(
        controller.validateBooking(),
        'Pilih layanan laundry terlebih dahulu.',
      );

      controller.selectService(controller.services.first);
      expect(
        controller.validateBooking(),
        'Masukkan estimasi berat pakaian terlebih dahulu.',
      );

      controller.weightController.text = '0';
      controller.onWeightChanged('0');
      expect(
        controller.validateBooking(),
        'Estimasi berat harus lebih besar dari 0 kg.',
      );

      controller.weightController.text = '2.5';
      controller.onWeightChanged('2.5');
      expect(controller.validateBooking(), isNull);
      expect(controller.estimatedCost, (6000 * 2.5).round());

      controller.onClose();
      fakeRepo.dispose();
    });
  });

  group('CustomerTrackingController & CustomerHistoryController', () {
    test('supports demo data and empty state transitions', () {
      final tracking = CustomerTrackingController();
      tracking.onInit();
      expect(tracking.activeOrders, isNotEmpty);
      tracking.clearOrders();
      expect(tracking.activeOrders, isEmpty);

      final history = CustomerHistoryController();
      history.onInit();
      expect(history.historyOrders, isNotEmpty);
      history.clearHistory();
      expect(history.historyOrders, isEmpty);
    });
  });
}

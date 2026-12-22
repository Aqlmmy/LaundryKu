import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/models/user_model.dart';
import 'package:laundryku/data/repositories/order_repository.dart';
import 'package:laundryku/data/services/auth_service.dart';
import 'package:laundryku/data/services/user_profile_service.dart';
import 'package:laundryku/modules/auth/controllers/auth_controller.dart';
import 'package:laundryku/modules/customer/controllers/customer_booking_controller.dart';
import 'package:laundryku/modules/customer/controllers/customer_history_controller.dart';
import 'package:laundryku/modules/customer/controllers/customer_tracking_controller.dart';

import 'helpers/fake_order_repository.dart';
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
        estimatedWeight: 3.0,
        estimatedPrice: 24000,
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
    test(
        'loads active services, validates booking, and creates Firestore order',
        () async {
      final fakeServiceRepo = FakeServiceRepository();
      final fakeOrderRepo = FakeOrderRepository();
      final authController = AuthController(
        authService: AuthService(),
        userProfileService: UserProfileService(),
      );
      authController.currentUserProfile.value = UserModel(
        uid: 'cust_1',
        name: 'Siti',
        phoneNumber: '+6281234567890',
        role: UserRole.customer,
        createdAt: DateTime(2026, 12, 23),
      );

      final controller = CustomerBookingController(
        serviceRepository: fakeServiceRepo,
        orderRepository: fakeOrderRepo,
        authController: authController,
      );
      controller.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(controller.services.length, 1);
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
      controller.notesController.text = 'Pisahkan baju putih';
      expect(controller.validateBooking(), isNull);
      expect(controller.estimatedCost, 15000);

      final createdOrderId = await controller.submitOrder();
      expect(createdOrderId, isNotNull);

      controller.onClose();
      authController.onClose();
      fakeServiceRepo.dispose();
      fakeOrderRepo.dispose();
    });
  });

  group('CustomerTrackingController & CustomerHistoryController', () {
    test('filters only logged-in customer orders and cleans up subscriptions',
        () async {
      final fakeOrderRepo = FakeOrderRepository();
      final authController = AuthController(
        authService: AuthService(),
        userProfileService: UserProfileService(),
      );
      authController.currentUserProfile.value = UserModel(
        uid: 'cust_1',
        name: 'Siti',
        phoneNumber: '+6281234567890',
        role: UserRole.customer,
        createdAt: DateTime(2026, 12, 23),
      );

      final tracking = CustomerTrackingController(
        orderRepository: fakeOrderRepo,
        authController: authController,
      );
      tracking.onInit();
      await Future<void>.delayed(Duration.zero);

      // Hanya 1 order aktif milik cust_1 (picked_up & cust_other tidak masuk)
      expect(tracking.activeOrders.length, 1);
      expect(tracking.activeOrders.first.customerId, 'cust_1');
      expect(fakeOrderRepo.activeListenerCount, 1);

      final history = CustomerHistoryController(
        orderRepository: fakeOrderRepo,
        authController: authController,
      );
      history.onInit();
      await Future<void>.delayed(Duration.zero);

      // Seluruh 2 order milik cust_1, cust_other tidak masuk
      expect(history.historyOrders.length, 2);
      expect(
        history.historyOrders.every((o) => o.customerId == 'cust_1'),
        isTrue,
      );
      expect(fakeOrderRepo.activeListenerCount, 2);

      tracking.onClose();
      history.onClose();
      expect(fakeOrderRepo.activeListenerCount, 0);

      authController.onClose();
      fakeOrderRepo.dispose();
    });

    test('sets errorMessage when OrderRepository emits error', () async {
      final fakeOrderRepo = FakeOrderRepository(
        emitError: const OrderFailure('Akses ditolak.'),
      );
      final authController = AuthController(
        authService: AuthService(),
        userProfileService: UserProfileService(),
      );
      authController.currentUserProfile.value = UserModel(
        uid: 'cust_1',
        name: 'Siti',
        phoneNumber: '+6281234567890',
        role: UserRole.customer,
        createdAt: DateTime(2026, 12, 23),
      );

      final tracking = CustomerTrackingController(
        orderRepository: fakeOrderRepo,
        authController: authController,
      );
      tracking.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(tracking.isLoading.value, isFalse);
      expect(tracking.errorMessage.value, 'Akses ditolak.');

      tracking.onClose();
      authController.onClose();
      fakeOrderRepo.dispose();
    });

    test('falls back to cached orders when Firestore fails and resyncs online',
        () async {
      final cachedOrder = OrderModel(
        id: 'ord_cached_1',
        orderNumber: 'LK-CACHE1',
        customerId: 'cust_1',
        serviceId: 'srv_1',
        serviceName: 'Cuci Kering',
        pricePerKg: 6000,
        estimatedWeight: 2.0,
        estimatedPrice: 12000,
        notes: '',
        orderStatus: OrderStatus.washing,
        paymentStatus: PaymentStatus.unpaid,
        createdAt: DateTime(2026, 12, 23, 10, 0),
      );
      final fakeOrderRepo = FakeOrderRepository(
        cachedOrders: [cachedOrder],
        emitError: const OrderFailure('Offline'),
      );
      final authController = AuthController(
        authService: AuthService(),
        userProfileService: UserProfileService(),
      );
      authController.currentUserProfile.value = UserModel(
        uid: 'cust_1',
        name: 'Siti',
        phoneNumber: '+6281234567890',
        role: UserRole.customer,
        createdAt: DateTime(2026, 12, 23),
      );

      final tracking = CustomerTrackingController(
        orderRepository: fakeOrderRepo,
        authController: authController,
      );
      tracking.onInit();
      await Future<void>.delayed(Duration.zero);

      expect(tracking.isOfflineCache.value, isTrue);
      expect(tracking.errorMessage.value, isEmpty);
      expect(tracking.activeOrders.length, 1);
      expect(tracking.activeOrders.first.orderNumber, 'LK-CACHE1');

      // Simulasi koneksi kembali tersedia dan sinkron ulang
      fakeOrderRepo.emitError = null;
      tracking.subscribeActiveOrders();
      await Future<void>.delayed(Duration.zero);

      expect(tracking.isOfflineCache.value, isFalse);
      expect(tracking.activeOrders.first.orderNumber, 'LK-ORD101');

      tracking.onClose();
      authController.onClose();
      fakeOrderRepo.dispose();
    });
  });
}

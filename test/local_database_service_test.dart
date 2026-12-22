import 'package:flutter_test/flutter_test.dart';
import 'package:laundryku/data/models/laundry_service_model.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/services/local_database_service.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  late LocalDatabaseService dbService;

  setUp(() {
    dbService = LocalDatabaseService(
      databaseFactoryOverride: databaseFactoryFfi,
      databasePathOverride: inMemoryDatabasePath,
    );
  });

  tearDown(() async {
    await dbService.close();
  });

  group('LocalDatabaseService — cached_services', () {
    test('inserts, reads activeOnly, and upserts without duplication',
        () async {
      final now = DateTime(2026, 12, 23, 8, 0);
      await dbService.saveServices([
        LaundryServiceModel(
          id: 'srv_1',
          name: 'Cuci Kering',
          description: 'Cepat',
          pricePerKg: 6000,
          estimatedDays: 2,
          isActive: true,
          iconKey: 'laundry',
          createdAt: now,
          updatedAt: now,
        ),
        LaundryServiceModel(
          id: 'srv_2',
          name: 'Bed Cover',
          description: 'Tebal',
          pricePerKg: 15000,
          estimatedDays: 3,
          isActive: false,
          iconKey: 'bed',
          createdAt: now,
          updatedAt: now,
        ),
      ]);

      final all = await dbService.getCachedServices();
      expect(all.length, 2);

      final activeOnly = await dbService.getCachedServices(activeOnly: true);
      expect(activeOnly.length, 1);
      expect(activeOnly.first.id, 'srv_1');

      // Upsert dengan ID yang sama (tidak boleh duplikat)
      await dbService.saveServices([
        LaundryServiceModel(
          id: 'srv_1',
          name: 'Cuci Kering Updated',
          description: 'Lebih cepat',
          pricePerKg: 7000,
          estimatedDays: 1,
          isActive: true,
          iconKey: 'laundry',
          createdAt: now,
          updatedAt: now.add(const Duration(hours: 1)),
        ),
      ]);

      final afterUpsert = await dbService.getCachedServices();
      expect(afterUpsert.length, 1);
      expect(afterUpsert.first.name, 'Cuci Kering Updated');
      expect(afterUpsert.first.pricePerKg, 7000);
    });
  });

  group('LocalDatabaseService — cached_orders', () {
    OrderModel makeOrder({
      required String id,
      required String customerId,
      OrderStatus status = OrderStatus.pendingConfirmation,
      PaymentStatus payment = PaymentStatus.unpaid,
    }) {
      return OrderModel(
        id: id,
        orderNumber: 'LK-$id',
        customerId: customerId,
        customerName: 'User $customerId',
        customerPhone: '+6281234567890',
        serviceId: 'srv_1',
        serviceName: 'Cuci Kering',
        pricePerKg: 6000,
        estimatedWeight: 3.0,
        estimatedPrice: 18000,
        notes: 'Catatan',
        orderStatus: status,
        paymentStatus: payment,
        createdAt: DateTime(2026, 12, 23, 9, 0),
      );
    }

    test('isolates orders by customerId and scope, and upserts cleanly',
        () async {
      await dbService.saveCustomerOrders('cust_1', [
        makeOrder(
          id: 'ord_1',
          customerId: 'cust_1',
          status: OrderStatus.washing,
        ),
        makeOrder(
          id: 'ord_2',
          customerId: 'cust_1',
          status: OrderStatus.pickedUp,
          payment: PaymentStatus.paid,
        ),
        // Order milik customer lain harus terfilter oleh saveCustomerOrders
        makeOrder(
          id: 'ord_other',
          customerId: 'cust_2',
        ),
      ]);

      await dbService.saveOwnerOrders([
        makeOrder(
            id: 'ord_1', customerId: 'cust_1', status: OrderStatus.drying),
        makeOrder(id: 'ord_other', customerId: 'cust_2'),
      ]);

      final cust1All = await dbService.getCachedCustomerOrders('cust_1');
      expect(cust1All.length, 2);
      expect(cust1All.every((o) => o.customerId == 'cust_1'), isTrue);

      final cust1Active = await dbService.getCachedCustomerOrders(
        'cust_1',
        activeOnly: true,
      );
      expect(cust1Active.length, 1);
      expect(cust1Active.first.id, 'ord_1');
      expect(cust1Active.first.orderStatus, OrderStatus.washing);

      final cust2All = await dbService.getCachedCustomerOrders('cust_2');
      expect(cust2All, isEmpty);

      final ownerOrders = await dbService.getCachedOwnerOrders();
      expect(ownerOrders.length, 2);
      expect(
        ownerOrders.firstWhere((o) => o.id == 'ord_1').orderStatus,
        OrderStatus.drying,
      );

      // Clear cache saat logout
      await dbService.clearAllCache();
      expect(await dbService.getCachedServices(), isEmpty);
      expect(await dbService.getCachedCustomerOrders('cust_1'), isEmpty);
      expect(await dbService.getCachedOwnerOrders(), isEmpty);
    });
  });
}

import 'dart:async';

import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/models/order_status_log_model.dart';
import 'package:laundryku/data/repositories/order_repository.dart';

/// Fake [OrderRepository] untuk pengujian unit dan widget tanpa Firestore nyata.
class FakeOrderRepository extends OrderRepository {
  FakeOrderRepository({
    List<OrderModel>? initialOrders,
    List<OrderModel>? cachedOrders,
    this.emitError,
  })  : _orders = List<OrderModel>.from(
          initialOrders ??
              [
                OrderModel(
                  id: 'ord_cust_1',
                  orderNumber: 'LK-ORD101',
                  customerId: 'cust_1',
                  customerName: 'Siti',
                  customerPhone: '+6281234567890',
                  serviceId: 'srv_1',
                  serviceName: 'Cuci Kering Lipat',
                  pricePerKg: 6000,
                  estimatedWeight: 3.0,
                  estimatedPrice: 18000,
                  notes: 'Pisahkan pakaian putih.',
                  orderStatus: OrderStatus.pendingConfirmation,
                  paymentStatus: PaymentStatus.unpaid,
                  createdAt: DateTime(2026, 12, 23, 10, 0),
                  estimatedCompletion: DateTime(2026, 12, 25, 10, 0),
                ),
                OrderModel(
                  id: 'ord_cust_2',
                  orderNumber: 'LK-ORD102',
                  customerId: 'cust_1',
                  customerName: 'Siti',
                  customerPhone: '+6281234567890',
                  serviceId: 'srv_1',
                  serviceName: 'Cuci Kering Lipat',
                  pricePerKg: 6000,
                  estimatedWeight: 2.0,
                  actualWeight: 2.5,
                  estimatedPrice: 12000,
                  finalPrice: 15000,
                  notes: '',
                  orderStatus: OrderStatus.pickedUp,
                  paymentStatus: PaymentStatus.paid,
                  createdAt: DateTime(2026, 12, 20, 9, 0),
                  estimatedCompletion: DateTime(2026, 12, 22, 9, 0),
                ),
                OrderModel(
                  id: 'ord_other_1',
                  orderNumber: 'LK-ORD201',
                  customerId: 'cust_other',
                  customerName: 'Andi',
                  customerPhone: '+6281298765432',
                  serviceId: 'srv_1',
                  serviceName: 'Cuci Kering Lipat',
                  pricePerKg: 6000,
                  estimatedWeight: 4.0,
                  estimatedPrice: 24000,
                  notes: '',
                  orderStatus: OrderStatus.washing,
                  paymentStatus: PaymentStatus.unpaid,
                  createdAt: DateTime(2026, 12, 23, 8, 0),
                  estimatedCompletion: DateTime(2026, 12, 25, 8, 0),
                ),
              ],
        ),
        _cachedOrders = List<OrderModel>.from(cachedOrders ?? const []);

  final List<OrderModel> _orders;
  final List<OrderModel> _cachedOrders;
  OrderFailure? emitError;
  final Map<String, List<OrderStatusLogModel>> _logs = {};
  int activeListenerCount = 0;

  final StreamController<List<OrderModel>> _ordersController =
      StreamController<List<OrderModel>>.broadcast();

  void _notify() {
    if (!_ordersController.isClosed) {
      _ordersController.add(List<OrderModel>.unmodifiable(_orders));
    }
  }

  @override
  Future<String> createOrder({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String serviceId,
    required double estimatedWeight,
    required String notes,
  }) async {
    final newId = 'ord_${DateTime.now().microsecondsSinceEpoch}';
    final now = DateTime.now();
    const pricePerKg = 6000;
    final newOrder = OrderModel(
      id: newId,
      orderNumber: 'LK-${newId.substring(4, 10).toUpperCase()}',
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      serviceId: serviceId,
      serviceName: 'Cuci Kering Lipat',
      pricePerKg: pricePerKg,
      estimatedWeight: estimatedWeight,
      estimatedPrice: (pricePerKg * estimatedWeight).round(),
      notes: notes,
      orderStatus: OrderStatus.pendingConfirmation,
      paymentStatus: PaymentStatus.unpaid,
      createdAt: now,
      estimatedCompletion: now.add(const Duration(days: 2)),
    );
    _orders.insert(0, newOrder);
    _logs[newId] = [
      OrderStatusLogModel(
        id: 'log_init',
        oldStatus: OrderStatus.pendingConfirmation,
        newStatus: OrderStatus.pendingConfirmation,
        timestamp: now,
        actorUid: customerId,
      ),
    ];
    _notify();
    return newId;
  }

  @override
  Stream<List<OrderModel>> watchCustomerOrders(String customerId) {
    if (emitError != null) {
      return Stream.error(emitError!);
    }
    return Stream<List<OrderModel>>.multi((controller) {
      activeListenerCount++;
      List<OrderModel> filter(List<OrderModel> source) {
        final list = source.where((o) => o.customerId == customerId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        return List<OrderModel>.unmodifiable(list);
      }

      controller.add(filter(_orders));
      final sub = _ordersController.stream.listen(
        (list) => controller.add(filter(list)),
        onError: controller.addError,
      );
      controller.onCancel = () {
        activeListenerCount--;
        return sub.cancel();
      };
    });
  }

  @override
  Stream<List<OrderModel>> watchCustomerActiveOrders(String customerId) {
    return watchCustomerOrders(customerId).map(
      (list) => List<OrderModel>.unmodifiable(
        list.where((o) => o.orderStatus.isActiveForCustomer),
      ),
    );
  }

  @override
  Stream<List<OrderModel>> watchAllOrders() {
    if (emitError != null) {
      return Stream.error(emitError!);
    }
    return Stream<List<OrderModel>>.multi((controller) {
      activeListenerCount++;
      controller.add(List<OrderModel>.unmodifiable(_orders));
      final sub = _ordersController.stream.listen(
        controller.add,
        onError: controller.addError,
      );
      controller.onCancel = () {
        activeListenerCount--;
        return sub.cancel();
      };
    });
  }

  @override
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    required String actorUid,
  }) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) throw const OrderFailure('Pesanan tidak ditemukan.');
    final current = _orders[index];
    if (current.orderStatus.isTerminal) {
      throw const OrderFailure(
        'Pesanan yang sudah diambil atau ditolak tidak dapat diubah lagi.',
      );
    }
    if (!current.orderStatus.canTransitionTo(newStatus)) {
      throw const OrderFailure('Transisi status tidak valid.');
    }
    _orders[index] = current.copyWith(orderStatus: newStatus);
    _logs.putIfAbsent(orderId, () => []).insert(
          0,
          OrderStatusLogModel(
            id: 'log_${DateTime.now().microsecondsSinceEpoch}',
            oldStatus: current.orderStatus,
            newStatus: newStatus,
            timestamp: DateTime.now(),
            actorUid: actorUid,
          ),
        );
    _notify();
  }

  @override
  Future<void> rejectOrder({
    required String orderId,
    required String actorUid,
  }) {
    return updateOrderStatus(
      orderId: orderId,
      newStatus: OrderStatus.rejected,
      actorUid: actorUid,
    );
  }

  @override
  Future<void> updateActualWeight({
    required String orderId,
    required double actualWeight,
    required String actorUid,
  }) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) throw const OrderFailure('Pesanan tidak ditemukan.');
    final current = _orders[index];
    if (current.orderStatus.isTerminal) {
      throw const OrderFailure('Pesanan terminal tidak dapat diubah.');
    }
    _orders[index] = current.copyWith(
      actualWeight: actualWeight,
      finalPrice: (current.pricePerKg * actualWeight).round(),
    );
    _notify();
  }

  @override
  Future<void> updatePaymentStatus({
    required String orderId,
    required PaymentStatus paymentStatus,
    required String actorUid,
  }) async {
    final index = _orders.indexWhere((o) => o.id == orderId);
    if (index == -1) throw const OrderFailure('Pesanan tidak ditemukan.');
    final current = _orders[index];
    if (current.orderStatus == OrderStatus.rejected) {
      throw const OrderFailure(
        'Status pembayaran tidak dapat diubah untuk pesanan yang ditolak.',
      );
    }
    _orders[index] = current.copyWith(paymentStatus: paymentStatus);
    _notify();
  }

  @override
  Stream<List<OrderStatusLogModel>> watchOrderStatusLogs(String orderId) {
    return Stream.value(
      List<OrderStatusLogModel>.unmodifiable(_logs[orderId] ?? const []),
    );
  }

  @override
  Future<List<OrderModel>> getCachedCustomerOrders(
    String customerId, {
    bool activeOnly = false,
  }) async {
    final filtered = _cachedOrders
        .where((o) => o.customerId == customerId)
        .where((o) => !activeOnly || o.orderStatus.isActiveForCustomer)
        .toList(growable: false);
    return List<OrderModel>.unmodifiable(filtered);
  }

  @override
  Future<List<OrderModel>> getCachedOwnerOrders() async {
    return List<OrderModel>.unmodifiable(_cachedOrders);
  }

  void dispose() {
    _ordersController.close();
  }
}

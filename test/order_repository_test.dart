import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundryku/data/models/order_model.dart';
import 'package:laundryku/data/models/order_status_log_model.dart';
import 'package:laundryku/data/repositories/order_repository.dart';

void main() {
  group('OrderModel & OrderStatusLogModel', () {
    test('fromMap and toMap parse and serialize Firestore fields accurately',
        () {
      final createdAt = DateTime(2026, 12, 23, 8, 30);
      final model = OrderModel.fromMap(
        <String, dynamic>{
          'orderNumber': 'LK-ABC123',
          'customerId': 'cust_1',
          'customerName': 'Siti',
          'customerPhone': '+6281234567890',
          'serviceId': 'srv_1',
          'serviceName': 'Cuci Setrika',
          'estimatedWeight': 3.0,
          'actualWeight': 3.5,
          'pricePerKg': 8000,
          'estimatedPrice': 24000,
          'finalPrice': 28000,
          'notes': 'Pisahkan baju putih',
          'status': 'completed',
          'paymentStatus': 'unpaid',
          'createdAt': Timestamp.fromDate(createdAt),
        },
        documentId: 'doc_1',
      );

      expect(model.id, 'doc_1');
      expect(model.orderNumber, 'LK-ABC123');
      expect(model.customerId, 'cust_1');
      expect(model.estimatedWeight, 3.0);
      expect(model.actualWeight, 3.5);
      expect(model.estimatedPrice, 24000);
      expect(model.finalPrice, 28000);
      expect(model.orderStatus, OrderStatus.completed);
      expect(model.paymentStatus, PaymentStatus.unpaid);

      final map = model.toMap();
      expect(map['status'], 'completed');
      expect(map['paymentStatus'], 'unpaid');
      expect(map['finalPrice'], 28000);
      expect(map['createdAt'], isA<Timestamp>());
    });

    test('OrderStatus enforces valid transitions and terminal lock', () {
      expect(
        OrderStatus.pendingConfirmation.canTransitionTo(OrderStatus.accepted),
        isTrue,
      );
      expect(
        OrderStatus.pendingConfirmation.canTransitionTo(OrderStatus.rejected),
        isTrue,
      );
      expect(
        OrderStatus.pendingConfirmation.canTransitionTo(OrderStatus.completed),
        isFalse,
      );
      expect(OrderStatus.pickedUp.isTerminal, isTrue);
      expect(OrderStatus.rejected.isTerminal, isTrue);
      expect(
          OrderStatus.pickedUp.canTransitionTo(OrderStatus.washing), isFalse);
      expect(
          OrderStatus.rejected.canTransitionTo(OrderStatus.accepted), isFalse);
    });

    test('OrderStatusLogModel parses status log map', () {
      final log = OrderStatusLogModel.fromMap(
        <String, dynamic>{
          'oldStatus': 'pending_confirmation',
          'newStatus': 'accepted',
          'timestamp': Timestamp.fromDate(DateTime(2026, 12, 23, 9, 0)),
          'actorUid': 'owner_1',
        },
        documentId: 'log_1',
      );
      expect(log.id, 'log_1');
      expect(log.oldStatus, OrderStatus.pendingConfirmation);
      expect(log.newStatus, OrderStatus.accepted);
      expect(log.actorUid, 'owner_1');
    });
  });

  group('OrderRepository without Firebase initialization', () {
    test('createOrder throws OrderFailure when unconfigured', () {
      final repo = OrderRepository();
      expect(
        () => repo.createOrder(
          customerId: 'cust_1',
          customerName: 'Siti',
          customerPhone: '+6281234567890',
          serviceId: 'srv_1',
          estimatedWeight: 2.0,
          notes: '',
        ),
        throwsA(isA<OrderFailure>()),
      );
    });

    test('watchAllOrders emits OrderFailure when unconfigured', () {
      final repo = OrderRepository();
      expect(repo.watchAllOrders(), emitsError(isA<OrderFailure>()));
    });
  });
}

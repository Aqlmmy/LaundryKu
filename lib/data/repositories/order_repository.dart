import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/laundry_service_model.dart';
import '../models/order_model.dart';
import '../models/order_status_log_model.dart';
import '../services/firebase_service.dart';
import '../services/local_database_service.dart';
import 'service_repository.dart';

/// Exception khusus operasi koleksi pesanan Firestore dengan pesan ramah pengguna.
class OrderFailure implements Exception {
  const OrderFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Repository untuk mengelola koleksi `orders` dan subcollection `order_status_logs`.
class OrderRepository {
  OrderRepository({
    FirebaseService? firebaseService,
    FirebaseFirestore? firestore,
    LocalDatabaseService? localDatabaseService,
  })  : _firebaseService = firebaseService ?? FirebaseService(),
        _firestoreOverride = firestore,
        _localDb = localDatabaseService;

  static const String ordersCollection = 'orders';
  static const String statusLogsSubcollection = 'order_status_logs';

  final FirebaseService _firebaseService;
  final FirebaseFirestore? _firestoreOverride;
  final LocalDatabaseService? _localDb;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _ordersCollection =>
      _firestore.collection(ordersCollection);

  /// Membuat pesanan baru menggunakan transaksi Firestore agar harga dan
  /// status aktif layanan dibaca langsung dari dokumen `services/{serviceId}`.
  Future<String> createOrder({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required String serviceId,
    required double estimatedWeight,
    required String notes,
  }) async {
    _ensureFirebaseInitialized();

    if (customerId.trim().isEmpty) {
      throw const OrderFailure('Sesi login tidak valid. Silakan login ulang.');
    }
    if (serviceId.trim().isEmpty) {
      throw const OrderFailure('Layanan laundry belum dipilih.');
    }
    if (estimatedWeight <= 0) {
      throw const OrderFailure('Estimasi berat harus lebih besar dari 0 kg.');
    }

    try {
      final serviceRef = _firestore
          .collection(ServiceRepository.servicesCollection)
          .doc(serviceId);
      final orderRef = _ordersCollection.doc();
      final logRef = orderRef.collection(statusLogsSubcollection).doc();
      final orderNumber = 'LK-${orderRef.id.substring(0, 6).toUpperCase()}';

      await _firestore.runTransaction((transaction) async {
        final serviceSnap = await transaction.get(serviceRef);
        if (!serviceSnap.exists) {
          throw const OrderFailure('Layanan yang dipilih tidak ditemukan.');
        }

        final service = LaundryServiceModel.fromFirestore(serviceSnap);
        if (!service.isActive) {
          throw const OrderFailure(
            'Layanan ini sedang tidak aktif. Silakan pilih layanan lain.',
          );
        }

        if (service.pricePerKg <= 0) {
          throw const OrderFailure('Tarif layanan tidak valid.');
        }

        final estimatedPrice = (service.pricePerKg * estimatedWeight).round();
        final estimatedCompletion = Timestamp.fromDate(
          DateTime.now().add(Duration(days: service.estimatedDays)),
        );

        transaction.set(orderRef, <String, dynamic>{
          'orderNumber': orderNumber,
          'customerId': customerId.trim(),
          'customerName': customerName.trim().isNotEmpty
              ? customerName.trim()
              : 'Pelanggan LaundryKu',
          'customerPhone': customerPhone.trim(),
          'serviceId': service.id,
          'serviceName': service.name,
          'estimatedWeight': estimatedWeight,
          'actualWeight': null,
          'pricePerKg': service.pricePerKg,
          'estimatedPrice': estimatedPrice,
          'finalPrice': null,
          'notes': notes.trim(),
          'status': OrderStatus.pendingConfirmation.value,
          'paymentStatus': PaymentStatus.unpaid.value,
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
          'estimatedCompletion': estimatedCompletion,
        });

        transaction.set(logRef, <String, dynamic>{
          'oldStatus': OrderStatus.pendingConfirmation.value,
          'newStatus': OrderStatus.pendingConfirmation.value,
          'timestamp': FieldValue.serverTimestamp(),
          'actorUid': customerId.trim(),
        });
      });

      return orderRef.id;
    } on OrderFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint('OrderRepository.createOrder error: ${e.runtimeType}');
      throw const OrderFailure('Gagal membuat pesanan. Silakan coba lagi.');
    }
  }

  /// Stream seluruh riwayat pesanan milik [customerId], diurutkan terbaru.
  Stream<List<OrderModel>> watchCustomerOrders(String customerId) {
    if (!_firebaseService.isInitialized) {
      return Stream.error(
        const OrderFailure(
          'Konfigurasi Firebase belum tersedia untuk memuat pesanan.',
        ),
      );
    }
    if (customerId.trim().isEmpty) {
      return Stream.value(const <OrderModel>[]);
    }

    return _ordersCollection
        .where('customerId', isEqualTo: customerId.trim())
        .snapshots()
        .map((snapshot) {
      final items =
          snapshot.docs.map(OrderModel.fromFirestore).toList(growable: true);
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      final result = List<OrderModel>.unmodifiable(items);
      _cacheCustomerOrdersSafely(customerId.trim(), result);
      return result;
    }).transform(
      StreamTransformer.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(_toOrderFailure(error));
        },
      ),
    );
  }

  /// Stream pesanan aktif milik [customerId] (selain `picked_up` dan `rejected`).
  Stream<List<OrderModel>> watchCustomerActiveOrders(String customerId) {
    return watchCustomerOrders(customerId).map(
      (orders) => List<OrderModel>.unmodifiable(
        orders.where((o) => o.orderStatus.isActiveForCustomer),
      ),
    );
  }

  /// Stream seluruh pesanan secara real-time untuk Owner.
  Stream<List<OrderModel>> watchAllOrders() {
    if (!_firebaseService.isInitialized) {
      return Stream.error(
        const OrderFailure(
          'Konfigurasi Firebase belum tersedia untuk memuat pesanan.',
        ),
      );
    }

    return _ordersCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final items =
          snapshot.docs.map(OrderModel.fromFirestore).toList(growable: false);
      _cacheOwnerOrdersSafely(items);
      return items;
    }).transform(
      StreamTransformer.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(_toOrderFailure(error));
        },
      ),
    );
  }

  /// Memperbarui status pengerjaan pesanan dan mencatat `order_status_logs`.
  Future<void> updateOrderStatus({
    required String orderId,
    required OrderStatus newStatus,
    required String actorUid,
  }) async {
    _ensureFirebaseInitialized();
    if (actorUid.trim().isEmpty) {
      throw const OrderFailure('Identitas aktor tidak valid.');
    }

    try {
      final orderRef = _ordersCollection.doc(orderId);
      final logRef = orderRef.collection(statusLogsSubcollection).doc();

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(orderRef);
        if (!snapshot.exists) {
          throw const OrderFailure('Pesanan tidak ditemukan.');
        }

        final current = OrderModel.fromFirestore(snapshot);
        if (current.orderStatus.isTerminal) {
          throw const OrderFailure(
            'Pesanan yang sudah diambil atau ditolak tidak dapat diubah lagi.',
          );
        }

        if (!current.orderStatus.canTransitionTo(newStatus)) {
          throw OrderFailure(
            'Perubahan status dari ${current.orderStatus.label} ke ${newStatus.label} tidak sesuai alur.',
          );
        }

        transaction.update(orderRef, <String, dynamic>{
          'status': newStatus.value,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        transaction.set(logRef, <String, dynamic>{
          'oldStatus': current.orderStatus.value,
          'newStatus': newStatus.value,
          'timestamp': FieldValue.serverTimestamp(),
          'actorUid': actorUid.trim(),
        });
      });
    } on OrderFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint('OrderRepository.updateOrderStatus error: ${e.runtimeType}');
      throw const OrderFailure(
        'Gagal memperbarui status pesanan. Silakan coba lagi.',
      );
    }
  }

  /// Menolak pesanan (mengubah status ke `rejected`, tanpa menghapus dokumen).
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

  /// Memperbarui berat aktual dan menghitung `finalPrice = actualWeight × snapshot pricePerKg`.
  Future<void> updateActualWeight({
    required String orderId,
    required double actualWeight,
    required String actorUid,
  }) async {
    _ensureFirebaseInitialized();
    if (actualWeight <= 0) {
      throw const OrderFailure('Berat aktual harus lebih besar dari 0 kg.');
    }

    try {
      final orderRef = _ordersCollection.doc(orderId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(orderRef);
        if (!snapshot.exists) {
          throw const OrderFailure('Pesanan tidak ditemukan.');
        }

        final current = OrderModel.fromFirestore(snapshot);
        if (current.orderStatus.isTerminal) {
          throw const OrderFailure(
            'Berat aktual tidak dapat diubah untuk pesanan yang sudah selesai diambil atau ditolak.',
          );
        }

        final computedFinalPrice = (current.pricePerKg * actualWeight).round();
        transaction.update(orderRef, <String, dynamic>{
          'actualWeight': actualWeight,
          'finalPrice': computedFinalPrice,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on OrderFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint('OrderRepository.updateActualWeight error: ${e.runtimeType}');
      throw const OrderFailure(
        'Gagal menyimpan berat aktual. Silakan coba lagi.',
      );
    }
  }

  /// Memperbarui status pembayaran secara manual (terpisah dari status pengerjaan).
  Future<void> updatePaymentStatus({
    required String orderId,
    required PaymentStatus paymentStatus,
    required String actorUid,
  }) async {
    _ensureFirebaseInitialized();
    if (actorUid.trim().isEmpty) {
      throw const OrderFailure('Identitas aktor tidak valid.');
    }

    try {
      final orderRef = _ordersCollection.doc(orderId);
      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(orderRef);
        if (!snapshot.exists) {
          throw const OrderFailure('Pesanan tidak ditemukan.');
        }

        final current = OrderModel.fromFirestore(snapshot);
        if (current.orderStatus == OrderStatus.rejected) {
          throw const OrderFailure(
            'Status pembayaran tidak dapat diubah untuk pesanan yang ditolak.',
          );
        }

        transaction.update(orderRef, <String, dynamic>{
          'paymentStatus': paymentStatus.value,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on OrderFailure {
      rethrow;
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint('OrderRepository.updatePaymentStatus error: ${e.runtimeType}');
      throw const OrderFailure(
        'Gagal memperbarui status pembayaran. Silakan coba lagi.',
      );
    }
  }

  /// Stream riwayat log perubahan status pada subcollection `order_status_logs`.
  Stream<List<OrderStatusLogModel>> watchOrderStatusLogs(String orderId) {
    if (!_firebaseService.isInitialized || orderId.trim().isEmpty) {
      return Stream.value(const <OrderStatusLogModel>[]);
    }

    return _ordersCollection
        .doc(orderId)
        .collection(statusLogsSubcollection)
        .orderBy('timestamp', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(OrderStatusLogModel.fromFirestore)
              .toList(growable: false),
        )
        .transform(
      StreamTransformer.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(_toOrderFailure(error));
        },
      ),
    );
  }

  /// Membaca cache pesanan Customer dari SQLite terisolasi per [customerId].
  Future<List<OrderModel>> getCachedCustomerOrders(
    String customerId, {
    bool activeOnly = false,
  }) async {
    final db = _localDb;
    if (db == null) return const <OrderModel>[];
    try {
      return await db.getCachedCustomerOrders(
        customerId,
        activeOnly: activeOnly,
      );
    } catch (e) {
      debugPrint('OrderRepository.getCachedCustomerOrders error: $e');
      return const <OrderModel>[];
    }
  }

  /// Membaca cache pesanan Owner dari SQLite dalam scope Owner.
  Future<List<OrderModel>> getCachedOwnerOrders() async {
    final db = _localDb;
    if (db == null) return const <OrderModel>[];
    try {
      return await db.getCachedOwnerOrders();
    } catch (e) {
      debugPrint('OrderRepository.getCachedOwnerOrders error: $e');
      return const <OrderModel>[];
    }
  }

  void _cacheCustomerOrdersSafely(String customerId, List<OrderModel> orders) {
    final db = _localDb;
    if (db == null) return;
    unawaited(
      db.saveCustomerOrders(customerId, orders).catchError((e) {
        debugPrint('OrderRepository.saveCustomerOrders error: $e');
      }),
    );
  }

  void _cacheOwnerOrdersSafely(List<OrderModel> orders) {
    final db = _localDb;
    if (db == null) return;
    unawaited(
      db.saveOwnerOrders(orders).catchError((e) {
        debugPrint('OrderRepository.saveOwnerOrders error: $e');
      }),
    );
  }

  void _ensureFirebaseInitialized() {
    if (!_firebaseService.isInitialized) {
      throw const OrderFailure(
        'Konfigurasi Firebase belum tersedia. Periksa koneksi dan pengaturan Firebase.',
      );
    }
  }

  static OrderFailure _toOrderFailure(Object error) {
    if (error is OrderFailure) return error;
    if (error is FirebaseException) return _mapFirebaseException(error);
    return const OrderFailure('Gagal memuat data pesanan dari server.');
  }

  static OrderFailure _mapFirebaseException(FirebaseException exception) {
    debugPrint('OrderRepository: FirebaseException(code=${exception.code})');
    switch (exception.code) {
      case 'permission-denied':
        return const OrderFailure(
          'Akses ke data pesanan ditolak oleh Firestore Security Rules.',
        );
      case 'unavailable':
        return const OrderFailure(
          'Cloud Firestore sedang tidak terjangkau. Periksa koneksi internet Anda.',
        );
      case 'not-found':
        return const OrderFailure(
          'Data pesanan tidak ditemukan atau database Firestore belum aktif.',
        );
      case 'failed-precondition':
        return const OrderFailure(
          'Query pesanan memerlukan indeks Firestore. Periksa konfigurasi indeks di Firebase Console.',
        );
      default:
        return OrderFailure(
          'Operasi pesanan gagal (${exception.code}). Silakan coba lagi.',
        );
    }
  }
}

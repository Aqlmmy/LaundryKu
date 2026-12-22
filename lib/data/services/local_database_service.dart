import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/laundry_service_model.dart';
import '../models/order_model.dart';

/// Service penyimpanan cache lokal SQLite untuk layanan dan pesanan (Milestone 07A).
class LocalDatabaseService {
  LocalDatabaseService({
    DatabaseFactory? databaseFactoryOverride,
    String? databasePathOverride,
  })  : _databaseFactoryOverride = databaseFactoryOverride,
        _databasePathOverride = databasePathOverride;

  static const String databaseName = 'laundryku_cache.db';
  static const int databaseVersion = 1;

  static const String tableServices = 'cached_services';
  static const String tableOrders = 'cached_orders';

  static const String scopeCustomer = 'customer';
  static const String scopeOwner = 'owner';

  final DatabaseFactory? _databaseFactoryOverride;
  final String? _databasePathOverride;

  Database? _db;

  Future<Database> get database async {
    if (_db != null && _db!.isOpen) {
      return _db!;
    }
    _db = await _openDatabase();
    return _db!;
  }

  Future<Database> _openDatabase() async {
    final factory = _databaseFactoryOverride ?? databaseFactory;
    final dbPath = _databasePathOverride ??
        p.join(await factory.getDatabasesPath(), databaseName);

    return factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: databaseVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableServices (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        price_per_kg INTEGER NOT NULL,
        estimated_days INTEGER NOT NULL,
        is_active INTEGER NOT NULL,
        icon_key TEXT NOT NULL,
        created_at INTEGER,
        updated_at INTEGER,
        cached_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableOrders (
        id TEXT NOT NULL,
        scope TEXT NOT NULL,
        order_number TEXT NOT NULL,
        customer_id TEXT NOT NULL,
        customer_name TEXT NOT NULL,
        customer_phone TEXT NOT NULL,
        service_id TEXT NOT NULL,
        service_name TEXT NOT NULL,
        price_per_kg INTEGER NOT NULL,
        estimated_weight REAL NOT NULL,
        actual_weight REAL,
        estimated_price INTEGER NOT NULL,
        final_price INTEGER,
        notes TEXT NOT NULL,
        status TEXT NOT NULL,
        payment_status TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER,
        estimated_completion INTEGER,
        cached_at INTEGER NOT NULL,
        PRIMARY KEY (id, scope)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_cached_orders_scope_customer ON $tableOrders (scope, customer_id)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < newVersion) {
      await db.execute('DROP TABLE IF EXISTS $tableServices');
      await db.execute('DROP TABLE IF EXISTS $tableOrders');
      await _onCreate(db, newVersion);
    }
  }

  /// Menyimpan daftar layanan dari Firestore ke SQLite menggunakan batch upsert.
  Future<void> saveServices(
    List<LaundryServiceModel> services, {
    bool replaceExisting = true,
  }) async {
    final db = await database;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      final batch = txn.batch();
      if (replaceExisting) {
        batch.delete(tableServices);
      }
      for (final service in services) {
        batch.insert(
          tableServices,
          <String, Object?>{
            'id': service.id,
            'name': service.name,
            'description': service.description,
            'price_per_kg': service.pricePerKg,
            'estimated_days': service.estimatedDays,
            'is_active': service.isActive ? 1 : 0,
            'icon_key': service.iconKey,
            'created_at': service.createdAt?.millisecondsSinceEpoch,
            'updated_at': service.updatedAt?.millisecondsSinceEpoch,
            'cached_at': nowMillis,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Membaca cache layanan dari SQLite.
  Future<List<LaundryServiceModel>> getCachedServices({
    bool activeOnly = false,
  }) async {
    final db = await database;
    final rows = await db.query(
      tableServices,
      where: activeOnly ? 'is_active = ?' : null,
      whereArgs: activeOnly ? <Object?>[1] : null,
      orderBy: activeOnly ? 'name COLLATE NOCASE ASC' : 'created_at DESC',
    );

    return rows.map(_serviceFromRow).toList(growable: false);
  }

  /// Menyimpan daftar pesanan Customer ke SQLite terisolasi berdasarkan [customerId].
  Future<void> saveCustomerOrders(
    String customerId,
    List<OrderModel> orders,
  ) async {
    if (customerId.trim().isEmpty) return;
    final db = await database;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;
    final trimmedUid = customerId.trim();

    await db.transaction((txn) async {
      final batch = txn.batch();
      batch.delete(
        tableOrders,
        where: 'scope = ? AND customer_id = ?',
        whereArgs: <Object?>[scopeCustomer, trimmedUid],
      );
      for (final order in orders) {
        if (order.customerId.trim() != trimmedUid) continue;
        batch.insert(
          tableOrders,
          _orderToRow(order, scope: scopeCustomer, cachedAt: nowMillis),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Membaca cache pesanan Customer berdasarkan [customerId].
  Future<List<OrderModel>> getCachedCustomerOrders(
    String customerId, {
    bool activeOnly = false,
  }) async {
    if (customerId.trim().isEmpty) return const <OrderModel>[];
    final db = await database;
    final rows = await db.query(
      tableOrders,
      where: 'scope = ? AND customer_id = ?',
      whereArgs: <Object?>[scopeCustomer, customerId.trim()],
      orderBy: 'created_at DESC',
    );

    final orders = rows.map(_orderFromRow).toList(growable: false);
    if (!activeOnly) return orders;
    return orders
        .where((o) => o.orderStatus.isActiveForCustomer)
        .toList(growable: false);
  }

  /// Menyimpan daftar seluruh pesanan Owner ke SQLite dalam scope Owner.
  Future<void> saveOwnerOrders(List<OrderModel> orders) async {
    final db = await database;
    final nowMillis = DateTime.now().millisecondsSinceEpoch;

    await db.transaction((txn) async {
      final batch = txn.batch();
      batch.delete(
        tableOrders,
        where: 'scope = ?',
        whereArgs: <Object?>[scopeOwner],
      );
      for (final order in orders) {
        batch.insert(
          tableOrders,
          _orderToRow(order, scope: scopeOwner, cachedAt: nowMillis),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit(noResult: true);
    });
  }

  /// Membaca cache pesanan Owner dari SQLite.
  Future<List<OrderModel>> getCachedOwnerOrders() async {
    final db = await database;
    final rows = await db.query(
      tableOrders,
      where: 'scope = ?',
      whereArgs: <Object?>[scopeOwner],
      orderBy: 'created_at DESC',
    );

    return rows.map(_orderFromRow).toList(growable: false);
  }

  /// Membersihkan seluruh cache lokal (dipanggil saat logout agar data tidak bocor).
  Future<void> clearAllCache() async {
    try {
      final db = await database;
      await db.transaction((txn) async {
        await txn.delete(tableOrders);
        await txn.delete(tableServices);
      });
    } catch (e) {
      debugPrint('LocalDatabaseService.clearAllCache: $e');
    }
  }

  /// Menutup koneksi database SQLite.
  Future<void> close() async {
    if (_db != null && _db!.isOpen) {
      await _db!.close();
      _db = null;
    }
  }

  Map<String, Object?> _orderToRow(
    OrderModel order, {
    required String scope,
    required int cachedAt,
  }) {
    return <String, Object?>{
      'id': order.id,
      'scope': scope,
      'order_number': order.orderNumber,
      'customer_id': order.customerId,
      'customer_name': order.customerName,
      'customer_phone': order.customerPhone,
      'service_id': order.serviceId,
      'service_name': order.serviceName,
      'price_per_kg': order.pricePerKg,
      'estimated_weight': order.estimatedWeight,
      'actual_weight': order.actualWeight,
      'estimated_price': order.estimatedPrice,
      'final_price': order.finalPrice,
      'notes': order.notes,
      'status': order.orderStatus.value,
      'payment_status': order.paymentStatus.value,
      'created_at': order.createdAt.millisecondsSinceEpoch,
      'updated_at': order.updatedAt?.millisecondsSinceEpoch,
      'estimated_completion': order.estimatedCompletion?.millisecondsSinceEpoch,
      'cached_at': cachedAt,
    };
  }

  LaundryServiceModel _serviceFromRow(Map<String, Object?> row) {
    return LaundryServiceModel(
      id: row['id'] as String? ?? '',
      name: row['name'] as String? ?? '',
      description: row['description'] as String? ?? '',
      pricePerKg: (row['price_per_kg'] as num?)?.toInt() ?? 0,
      estimatedDays: (row['estimated_days'] as num?)?.toInt() ?? 1,
      isActive: ((row['is_active'] as num?)?.toInt() ?? 1) == 1,
      iconKey: row['icon_key'] as String? ?? 'laundry',
      createdAt: _millisToDateTime(row['created_at']),
      updatedAt: _millisToDateTime(row['updated_at']),
    );
  }

  OrderModel _orderFromRow(Map<String, Object?> row) {
    return OrderModel(
      id: row['id'] as String? ?? '',
      orderNumber: row['order_number'] as String? ?? '',
      customerId: row['customer_id'] as String? ?? '',
      customerName: row['customer_name'] as String? ?? 'Pelanggan',
      customerPhone: row['customer_phone'] as String? ?? '',
      serviceId: row['service_id'] as String? ?? '',
      serviceName: row['service_name'] as String? ?? '',
      pricePerKg: (row['price_per_kg'] as num?)?.toInt() ?? 0,
      estimatedWeight: (row['estimated_weight'] as num?)?.toDouble() ?? 0,
      actualWeight: (row['actual_weight'] as num?)?.toDouble(),
      estimatedPrice: (row['estimated_price'] as num?)?.toInt() ?? 0,
      finalPrice: (row['final_price'] as num?)?.toInt(),
      notes: row['notes'] as String? ?? '',
      orderStatus: OrderStatus.fromString(row['status'] as String?),
      paymentStatus: PaymentStatus.fromString(row['payment_status'] as String?),
      createdAt: _millisToDateTime(row['created_at']) ?? DateTime.now(),
      updatedAt: _millisToDateTime(row['updated_at']),
      estimatedCompletion: _millisToDateTime(row['estimated_completion']),
    );
  }

  DateTime? _millisToDateTime(Object? raw) {
    if (raw is int) {
      return DateTime.fromMillisecondsSinceEpoch(raw);
    }
    return null;
  }
}

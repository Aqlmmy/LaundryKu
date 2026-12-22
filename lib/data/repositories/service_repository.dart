import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/laundry_service_model.dart';
import '../services/firebase_service.dart';
import '../services/local_database_service.dart';

/// Exception khusus operasi koleksi layanan Firestore dengan pesan ramah pengguna.
class ServiceFailure implements Exception {
  const ServiceFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Repository untuk mengelola koleksi `services` pada Cloud Firestore.
class ServiceRepository {
  ServiceRepository({
    FirebaseService? firebaseService,
    FirebaseFirestore? firestore,
    LocalDatabaseService? localDatabaseService,
  })  : _firebaseService = firebaseService ?? FirebaseService(),
        _firestoreOverride = firestore,
        _localDb = localDatabaseService;

  static const String servicesCollection = 'services';

  final FirebaseService _firebaseService;
  final FirebaseFirestore? _firestoreOverride;
  final LocalDatabaseService? _localDb;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _collection =>
      _firestore.collection(servicesCollection);

  /// Stream seluruh layanan secara real-time untuk Owner.
  Stream<List<LaundryServiceModel>> watchAllServices() {
    if (!_firebaseService.isInitialized) {
      return Stream.error(
        const ServiceFailure(
          'Konfigurasi Firebase belum tersedia untuk memuat layanan.',
        ),
      );
    }

    return _collection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map(LaundryServiceModel.fromFirestore)
          .toList(growable: false);
      _cacheServicesSafely(items, replaceExisting: true);
      return items;
    }).transform(
      StreamTransformer.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(_toServiceFailure(error));
        },
      ),
    );
  }

  /// Stream layanan aktif (`isActive == true`) secara real-time untuk Customer.
  Stream<List<LaundryServiceModel>> watchActiveServices() {
    if (!_firebaseService.isInitialized) {
      return Stream.error(
        const ServiceFailure(
          'Konfigurasi Firebase belum tersedia untuk memuat layanan.',
        ),
      );
    }

    return _collection
        .where('isActive', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      final items = snapshot.docs
          .map(LaundryServiceModel.fromFirestore)
          .toList(growable: true);
      items
          .sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      final result = List<LaundryServiceModel>.unmodifiable(items);
      _cacheServicesSafely(result, replaceExisting: true);
      return result;
    }).transform(
      StreamTransformer.fromHandlers(
        handleError: (error, stackTrace, sink) {
          sink.addError(_toServiceFailure(error));
        },
      ),
    );
  }

  /// Menambahkan layanan baru ke Firestore dengan server timestamp.
  Future<void> addService({
    required String name,
    required String description,
    required int pricePerKg,
    required int estimatedDays,
    String iconKey = 'laundry',
  }) async {
    _ensureFirebaseInitialized();
    try {
      await _collection.add(<String, dynamic>{
        'name': name.trim(),
        'description': description.trim(),
        'pricePerKg': pricePerKg,
        'estimatedDays': estimatedDays,
        'isActive': true,
        'iconKey': iconKey,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint('ServiceRepository.addService error: ${e.runtimeType}');
      throw const ServiceFailure(
          'Gagal menambahkan layanan. Silakan coba lagi.');
    }
  }

  /// Memperbarui data layanan pada Firestore dengan server timestamp.
  Future<void> updateService({
    required String id,
    required String name,
    required String description,
    required int pricePerKg,
    required int estimatedDays,
  }) async {
    _ensureFirebaseInitialized();
    try {
      await _collection.doc(id).update(<String, dynamic>{
        'name': name.trim(),
        'description': description.trim(),
        'pricePerKg': pricePerKg,
        'estimatedDays': estimatedDays,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint('ServiceRepository.updateService error: ${e.runtimeType}');
      throw const ServiceFailure(
          'Gagal memperbarui layanan. Silakan coba lagi.');
    }
  }

  /// Menghapus layanan dari Firestore.
  Future<void> deleteService(String id) async {
    _ensureFirebaseInitialized();
    try {
      await _collection.doc(id).delete();
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint('ServiceRepository.deleteService error: ${e.runtimeType}');
      throw const ServiceFailure('Gagal menghapus layanan. Silakan coba lagi.');
    }
  }

  /// Mengubah status aktif/nonaktif layanan pada Firestore.
  Future<void> toggleServiceActive({
    required String id,
    required bool isActive,
  }) async {
    _ensureFirebaseInitialized();
    try {
      await _collection.doc(id).update(<String, dynamic>{
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw _mapFirebaseException(e);
    } catch (e) {
      debugPrint(
          'ServiceRepository.toggleServiceActive error: ${e.runtimeType}');
      throw const ServiceFailure(
        'Gagal mengubah status layanan. Silakan coba lagi.',
      );
    }
  }

  /// Membaca layanan tersimpan dari cache SQLite lokal.
  Future<List<LaundryServiceModel>> getCachedServices({
    bool activeOnly = false,
  }) async {
    final db = _localDb;
    if (db == null) return const <LaundryServiceModel>[];
    try {
      return await db.getCachedServices(activeOnly: activeOnly);
    } catch (e) {
      debugPrint('ServiceRepository.getCachedServices error: $e');
      return const <LaundryServiceModel>[];
    }
  }

  void _cacheServicesSafely(
    List<LaundryServiceModel> items, {
    required bool replaceExisting,
  }) {
    final db = _localDb;
    if (db == null) return;
    unawaited(
      db.saveServices(items, replaceExisting: replaceExisting).catchError((e) {
        debugPrint('ServiceRepository.saveServices error: $e');
      }),
    );
  }

  void _ensureFirebaseInitialized() {
    if (!_firebaseService.isInitialized) {
      throw const ServiceFailure(
        'Konfigurasi Firebase belum tersedia. Periksa koneksi dan pengaturan Firebase.',
      );
    }
  }

  static ServiceFailure _toServiceFailure(Object error) {
    if (error is ServiceFailure) return error;
    if (error is FirebaseException) return _mapFirebaseException(error);
    return const ServiceFailure('Gagal memuat data layanan dari server.');
  }

  static ServiceFailure _mapFirebaseException(FirebaseException exception) {
    debugPrint(
      'ServiceRepository: FirebaseException(code=${exception.code})',
    );
    switch (exception.code) {
      case 'permission-denied':
        return const ServiceFailure(
          'Akses ke data layanan ditolak oleh Firestore Security Rules.',
        );
      case 'unavailable':
        return const ServiceFailure(
          'Cloud Firestore sedang tidak terjangkau. Periksa koneksi internet Anda.',
        );
      case 'not-found':
        return const ServiceFailure(
          'Data layanan tidak ditemukan atau database Firestore belum aktif.',
        );
      case 'failed-precondition':
        return const ServiceFailure(
          'Query layanan memerlukan indeks Firestore. Periksa konfigurasi indeks di Firebase Console.',
        );
      default:
        return ServiceFailure(
          'Operasi layanan gagal (${exception.code}). Silakan coba lagi.',
        );
    }
  }
}

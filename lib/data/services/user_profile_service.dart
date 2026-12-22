import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import 'firebase_service.dart';

/// Exception khusus operasi profil pengguna dengan pesan ramah pengguna.
class UserProfileFailure implements Exception {
  const UserProfileFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service untuk membaca dan membuat profil pengguna di Cloud Firestore.
class UserProfileService {
  UserProfileService({
    FirebaseService? firebaseService,
    FirebaseFirestore? firestore,
  })  : _firebaseService = firebaseService ?? FirebaseService(),
        _firestoreOverride = firestore;

  static const String usersCollection = 'users';

  final FirebaseService _firebaseService;
  final FirebaseFirestore? _firestoreOverride;

  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  /// Mengambil profil pengguna berdasarkan [uid].
  ///
  /// Jika dokumen belum ada, service membuat profil baru dengan role default
  /// [UserRole.customer]. Role [UserRole.owner] tidak pernah diberikan lewat
  /// registrasi publik dan profil yang sudah ada tidak akan diturunkan ke customer.
  Future<UserModel> getOrCreateProfile({
    required String uid,
    required String phoneNumber,
    String defaultName = 'Pelanggan LaundryKu',
  }) async {
    if (!_firebaseService.isInitialized) {
      throw const UserProfileFailure(
        'Konfigurasi Firebase belum tersedia untuk memuat profil.',
      );
    }

    if (uid.trim().isEmpty) {
      throw const UserProfileFailure(
        'Identitas pengguna tidak valid. Silakan login ulang.',
      );
    }

    try {
      final docRef = _firestore.collection(usersCollection).doc(uid);
      final snapshot = await docRef.get();

      if (snapshot.exists) {
        final data = snapshot.data();
        if (data == null) {
          throw const UserProfileFailure(
            'Data profil pengguna kosong atau tidak dapat dibaca.',
          );
        }
        final existingProfile = UserModel.fromMap(data, documentId: uid);
        debugPrint(
          'UserProfileService.getOrCreateProfile: profil ditemukan (role=${existingProfile.role.value})',
        );
        return existingProfile;
      }

      final newProfile = UserModel(
        uid: uid,
        name: defaultName,
        phoneNumber: phoneNumber,
        role: UserRole.customer,
        createdAt: DateTime.now(),
      );

      await docRef.set(newProfile.toMap());
      debugPrint(
        'UserProfileService.getOrCreateProfile: profil baru dibuat (role=${newProfile.role.value})',
      );
      return newProfile;
    } on UserProfileFailure {
      rethrow;
    } on FirebaseException catch (e) {
      debugPrint(
        'UserProfileService.getOrCreateProfile: FirebaseException(code=${e.code})',
      );
      throw UserProfileFailure(_mapFirestoreException(e));
    } on SocketException {
      throw const UserProfileFailure(
        'Koneksi internet bermasalah saat memuat profil pengguna.',
      );
    } on TimeoutException {
      throw const UserProfileFailure(
        'Waktu tunggu habis saat memuat profil pengguna.',
      );
    } catch (e) {
      debugPrint(
        'UserProfileService.getOrCreateProfile: unexpected error (${e.runtimeType})',
      );
      throw const UserProfileFailure(
        'Gagal memuat profil pengguna. Silakan coba lagi.',
      );
    }
  }

  /// Membaca profil pengguna tanpa membuat dokumen baru.
  Future<UserModel?> fetchProfile(String uid) async {
    if (!_firebaseService.isInitialized || uid.trim().isEmpty) {
      return null;
    }

    try {
      final snapshot =
          await _firestore.collection(usersCollection).doc(uid).get();
      if (!snapshot.exists || snapshot.data() == null) {
        return null;
      }
      return UserModel.fromMap(snapshot.data()!, documentId: uid);
    } on FirebaseException catch (e) {
      debugPrint(
        'UserProfileService.fetchProfile: FirebaseException(code=${e.code})',
      );
      throw UserProfileFailure(_mapFirestoreException(e));
    } catch (_) {
      throw const UserProfileFailure(
        'Gagal memuat profil pengguna. Silakan coba lagi.',
      );
    }
  }

  static String _mapFirestoreException(FirebaseException exception) {
    switch (exception.code) {
      case 'permission-denied':
        return 'Akses ke data profil ditolak. Periksa Firestore Security Rules.';
      case 'unavailable':
        return 'Layanan Cloud Firestore sedang tidak terjangkau. Periksa koneksi internet Anda.';
      case 'not-found':
        return 'Database Cloud Firestore belum tersedia atau belum diaktifkan di Firebase Console.';
      default:
        return 'Gagal memuat profil pengguna (${exception.code}). Silakan coba lagi.';
    }
  }
}

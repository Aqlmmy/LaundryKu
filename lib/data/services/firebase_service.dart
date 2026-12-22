import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../../firebase_options.dart';

/// Service untuk menginisialisasi dan memantau kesiapan Firebase.
class FirebaseService {
  static bool _isInitialized = false;
  static String? _initError;

  bool get isInitialized => _isInitialized;
  String? get initError => _initError;

  /// Menginisialisasi Firebase saat aplikasi dimulai.
  ///
  /// Menggunakan [DefaultFirebaseOptions.currentPlatform]. Jika platform
  /// belum dikonfigurasi, error ditangani secara aman agar aplikasi tetap
  /// dapat berjalan tanpa crash.
  static Future<void> initialize() async {
    try {
      if (Firebase.apps.isNotEmpty) {
        _isInitialized = true;
        _initError = null;
        return;
      }

      final app = await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );
      _isInitialized = true;
      _initError = null;
      debugPrint(
        'FirebaseService.initialize: berhasil (app=${app.name}, isInitialized=$_isInitialized)',
      );
    } catch (e) {
      _isInitialized = false;
      _initError = 'Konfigurasi Firebase belum tersedia untuk platform ini.';
      debugPrint('FirebaseService.initialize: $e');
    }
  }
}
